import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:html' as html;

class ResumeMaker extends StatefulWidget {
  const ResumeMaker({super.key});

  @override
  State<ResumeMaker> createState() => _ResumeMakerState();
}

class _ResumeMakerState extends State<ResumeMaker> {
  final _formKey = GlobalKey<FormState>();
  final String baseUrl = "http://127.0.0.1:5000";

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController degreeController = TextEditingController();
  final TextEditingController collegeController = TextEditingController();
  final TextEditingController universityController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController cgpaController = TextEditingController();
  
  List<TextEditingController> skillControllers = [TextEditingController()];
  List<TextEditingController> projectControllers = [TextEditingController()];
  List<TextEditingController> achievementControllers = [TextEditingController()];

  String selectedTemplate = "template1.html";
  String? studentId;
  bool isLoading = false;
  
  final emailPattern = r'^[a-z0-9._%+-]+@gmail\.com$';
  final phonePattern = r'^[6-9]\d{9}$';
  
  String? emailError;
  String? phoneError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Maker'),
        backgroundColor: const Color.fromARGB(255, 110, 177, 185),
        foregroundColor: const Color.fromARGB(255, 231, 222, 222),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildPersonalInfoSection(),
              const SizedBox(height: 20),
              _buildEducationSection(),
              const SizedBox(height: 20),
              _buildSkillsSection(),
              const SizedBox(height: 20),
              _buildProjectsSection(),
              const SizedBox(height: 20),
              _buildAchievementsSection(),
              const SizedBox(height: 20),
              _buildTemplateSection(),
              const SizedBox(height: 30),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Full Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email *',
                border: const OutlineInputBorder(),
                errorText: emailError,
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                setState(() {
                  emailError = _validateEmail(value);
                });
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Phone *',
                border: const OutlineInputBorder(),
                errorText: phoneError,
              ),
              keyboardType: TextInputType.phone,
              onChanged: (value) {
                setState(() {
                  phoneError = _validatePhone(value);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Education Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: degreeController,
              decoration: const InputDecoration(
                labelText: 'Degree *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Degree is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: collegeController,
              decoration: const InputDecoration(
                labelText: 'College *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'College is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: universityController,
              decoration: const InputDecoration(
                labelText: 'University *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'University is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: yearController,
                    decoration: const InputDecoration(
                      labelText: 'Year *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Year of Passing is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: cgpaController,
                    decoration: const InputDecoration(
                      labelText: 'CGPA',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Skills',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.blue),
                  onPressed: () {
                    setState(() {
                      skillControllers.add(TextEditingController());
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...skillControllers.asMap().entries.map((entry) {
              int index = entry.key;
              TextEditingController controller = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Skill ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (skillControllers.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            skillControllers.removeAt(index);
                          });
                        },
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Projects',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Color.fromARGB(255, 36, 134, 151)),
                  onPressed: () {
                    setState(() {
                      projectControllers.add(TextEditingController());
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...projectControllers.asMap().entries.map((entry) {
              int index = entry.key;
              TextEditingController controller = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Project ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (projectControllers.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            projectControllers.removeAt(index);
                          });
                        },
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Achievements',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.blue),
                  onPressed: () {
                    setState(() {
                      achievementControllers.add(TextEditingController());
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...achievementControllers.asMap().entries.map((entry) {
              int index = entry.key;
              TextEditingController controller = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Achievement ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (achievementControllers.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            achievementControllers.removeAt(index);
                          });
                        },
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resume Template',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: selectedTemplate,
              decoration: const InputDecoration(
                labelText: 'Select Template',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: "template1.html",
                  child: Text("Template 1"),
                ),
                DropdownMenuItem(
                  value: "template2.html",
                  child: Text("Template 2"),
                ),
                DropdownMenuItem(
                  value: "template3.html",
                  child: Text("Template 3"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedTemplate = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _submitAndGenerate,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 160, 242, 245),
              foregroundColor: const Color.fromARGB(255, 169, 198, 221),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Submit & Generate Resume',
                    style: TextStyle(fontSize: 16),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        if (studentId != null)
          Text(
            'Resume saved! PDF will download automatically',
            style: TextStyle(color: Color.fromARGB(255, 110, 177, 185), fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(emailPattern).hasMatch(value)) {
      return 'Please enter a valid Gmail address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(phonePattern).hasMatch(value)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  bool _validateForm() {
    setState(() {
      emailError = _validateEmail(emailController.text);
      phoneError = _validatePhone(phoneController.text);
    });
    return _formKey.currentState!.validate() && emailError == null && phoneError == null;
  }

  Future<void> _submitAndGenerate() async {
    if (!_validateForm()) {
      Fluttertoast.showToast(
        msg: "Please fix all validation errors",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      Map<String, dynamic> studentData = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "degree": degreeController.text,
        "college": collegeController.text,
        "university": universityController.text,
        "year": yearController.text,
        "cgpa": cgpaController.text.isEmpty ? "" : cgpaController.text,
        "skills": skillControllers
            .where((controller) => controller.text.isNotEmpty)
            .map((controller) => controller.text)
            .toList(),
        "projects": projectControllers
            .where((controller) => controller.text.isNotEmpty)
            .map((controller) => controller.text)
            .toList(),
        "achievements": achievementControllers
            .where((controller) => controller.text.isNotEmpty)
            .map((controller) => controller.text)
            .toList(),
      };

      if (studentId != null) {
        studentData["id"] = studentId;
      }

      final saveResponse = await http.post(
        Uri.parse('$baseUrl/student'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(studentData),
      );

      if (saveResponse.statusCode == 200) {
        final responseData = json.decode(saveResponse.body);
        studentId = responseData['id'];
        await _generateAndDownloadPDF();
      } else {
        final errorData = json.decode(saveResponse.body);
        Fluttertoast.showToast(
          msg: "Save Error: ${errorData['error']}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Network error: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _generateAndDownloadPDF() async {
    if (studentId == null) return;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/generate_resume'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "id": studentId,
          "template": selectedTemplate,
        }),
      );

      if (response.statusCode == 200) {
        final pdfBytes = response.bodyBytes;
        String fileName = "${nameController.text.replaceAll(' ', '_')}_resume.pdf";
        
        final blob = html.Blob([pdfBytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..style.display = 'none';
        
        html.document.body?.children.add(anchor);
        anchor.click();
        html.document.body?.children.remove(anchor);
        html.Url.revokeObjectUrl(url);

        Fluttertoast.showToast(
          msg: "PDF downloaded successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color.fromARGB(255, 117, 188, 206),
          textColor: Colors.white,
        );
      } else {
        final errorData = json.decode(response.body);
        Fluttertoast.showToast(
          msg: "PDF Generation Error: ${errorData['error']}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "PDF Download error: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    degreeController.dispose();
    collegeController.dispose();
    universityController.dispose();
    yearController.dispose();
    cgpaController.dispose();
    for (var controller in skillControllers) {
      controller.dispose();
    }
    for (var controller in projectControllers) {
      controller.dispose();
    }
    for (var controller in achievementControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}