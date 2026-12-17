import 'package:attendance_management_system/core/dialogs/delete_confirmation_dialog.dart';
import 'package:attendance_management_system/core/widgets/app_bar_widget.dart';
import 'package:attendance_management_system/core/widgets/app_drawer.dart';
import 'package:attendance_management_system/core/utils/uuid_util.dart';
import 'package:attendance_management_system/core/widgets/empty_state.dart';

import 'package:attendance_management_system/features/courses/models/course.dart';
import 'package:attendance_management_system/features/courses/pages/course_details_page.dart';
import 'package:attendance_management_system/features/courses/providers/course_details_provider.dart';
import 'package:attendance_management_system/features/levels/models/level.dart';
import 'package:attendance_management_system/features/courses/providers/course_provider.dart';
import 'package:attendance_management_system/features/levels/providers/level_provider.dart';
import 'package:attendance_management_system/features/courses/dialogs/course_form_dialog.dart';
import 'package:attendance_management_system/features/levels/dialogs/level_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../dashboard/widgets/dashboard_section.dart';
import '../widgets/course_page/course_card.dart';
import '../widgets/course_page/course_grid.dart';
import '../widgets/course_page/course_search_bar.dart';

class CoursePage extends StatefulWidget {
  const CoursePage({super.key});

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().loadCourses();
    });
  }

  Future<void> _showCreateCourseDialog() async {
    final levelProvider = context.read<LevelProvider>();
    final courseProvider = context.read<CourseProvider>();

    await showDialog(
      context: context,
      builder: (_) => CourseFormDialog(
        onAddLevel: () async {
          await showDialog(
            context: context,
            builder: (_) => LevelFormDialog(
              onSave: (name) async {
                return levelProvider.createLevel(
                  Level(
                    uuid: UuidUtil.generate(),
                    name: name,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
              },
            ),
          );

          await levelProvider.loadLevels();
        },
        onSave:
            (
              String code,
              String title,
              int levelId,
            ) async {
              return courseProvider.createCourse(
                Course(
                  uuid: '',
                  code: code,
                  title: title,
                  levelId: levelId,
                  status: 'active',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
              );
            },
      ),
    );
  }

  Future<void> _showEditCourseDialog(Course course) async {
    final levelProvider = context.read<LevelProvider>();
    final courseProvider = context.read<CourseProvider>();

    await showDialog(
      context: context,
      builder: (_) => CourseFormDialog(
        initialCode: course.code,
        initialTitle: course.title,
        initialLevelId: course.levelId,
        onAddLevel: () async {
          await showDialog(
            context: context,
            builder: (_) => LevelFormDialog(
              onSave: (name) async {
                return levelProvider.createLevel(
                  Level(
                    uuid: UuidUtil.generate(),
                    name: name,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
              },
            ),
          );

          await levelProvider.loadLevels();
        },

        onSave:
            (
              String code,
              String title,
              int levelId,
            ) async {
              return courseProvider.updateCourse(
                course.copyWith(
                  code: code,
                  title: title,
                  levelId: levelId,
                ),
              );
            },
      ),
    );
  }

  Future<void> _showDeleteCourseDialog(Course course) async {
    final courseProvider = context.read<CourseProvider>();
    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (_) => DeleteConfirmationDialog(
        title: 'Delete Course',
        itemName: '${course.code} - ${course.title}',
        onDelete: () async {
          final success = await courseProvider.deleteCourse(course.id!);

          if (!mounted) return;

          if (!success) {
            messenger.showSnackBar(
              const SnackBar(content: Text('Failed to delete course.')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final courses = courseProvider.courses;

    return Scaffold(
      appBar: const AppBarWidget(title: 'Courses'),
      endDrawer: const AppDrawer(),

      body: courseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                DashboardSection(
                  title: 'Manage Courses',
                  child: Column(
                    children: [
                      CourseSearchBar(
                        onChanged: (_) {},
                        controller: _searchController,
                        onAddPressed: _showCreateCourseDialog,
                      ),

                      const SizedBox(height: 12),

                      if (courses.isEmpty)
                        const EmptyState(
                          title: 'No Courses',
                          message: 'Create your first course.',
                          icon: Icons.menu_book_outlined,
                        )
                      else
                        CourseGrid(
                          children: courses
                              .map(
                                (course) => CourseCard(
                                  code: course.code,
                                  title: course.title,
                                  level: course.levelName ?? '-',
                                  studentCount: course.studentCount ?? 0,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChangeNotifierProvider(
                                          create: (_) =>
                                              CourseDetailsProvider(course)
                                                ..loadStudents()
                                                ..loadStatistics(course),
                                          child: CourseDetailsPage(
                                            course: course,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  onEdit: () => _showEditCourseDialog(course),
                                  onDelete: () =>
                                      _showDeleteCourseDialog(course),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}
