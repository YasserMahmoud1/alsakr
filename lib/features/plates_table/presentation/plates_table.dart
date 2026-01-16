// import 'package:alsaqr/core/themes/colors/app_colors.dart';
// import 'package:alsaqr/core/widgets/plates_generic_table.dart';
// import 'package:flutter/material.dart';

// class PlatesTableScreen extends StatelessWidget {
//   const PlatesTableScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         appBar: AppBar(
//           title: const Text('Plates Table'),
//           centerTitle: true,
//           bottom: TabBar(
//             labelColor: AppColors.primaryColor(context),
//             unselectedLabelColor: AppColors.textGrey(context),
//             indicatorColor: AppColors.primaryColor(context),
//             tabs: const [
//               Tab(text: 'My Plates'),
//               Tab(text: 'Found Plates'),
//             ],
//           ),
//         ),
//         body: const TabBarView(
//           children: [
//             PlatesGenericTable(plates: [],),
//             Center(child: Text("No Records here")),
//           ],
//         ),
//       ),
//     );
//   }
// }
