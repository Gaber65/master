import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/features/setting/profile/presentation/pages/doctor_cat/clinic_doctor_cubit.dart';
import '../../../../../generated/l10n.dart';
import 'doctor_cat/clinic_doctor_model.dart';

class ClinicDoctorScreen extends StatelessWidget {
  const ClinicDoctorScreen({
    super.key,
    required this.clinicCode,
  });

  final String clinicCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ClinicDoctorCubit()..getClinicDoctors(clinicCode),
      child: BlocConsumer<ClinicDoctorCubit, ClinicDoctorState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(S.of(context).clinicDoctor),
            ),
            body: (state is ClinicDoctorSuccess)
                ? ListView.builder(
                    itemBuilder: (context, index) {
                      if (state.model.data.isNotEmpty) {
                        return buildDetailsContent(state.model.data[index]);
                      } else {
                        return Image.network(
                            'https://img.freepik.com/premium-vector/data-management-share-information-protect-it-from-computer-viruses_68708-2932.jpg?w=740');
                      }
                    },
                    itemCount: state.model.data.length == 0
                        ? 1
                        : state.model.data.length,
                  )
                : FadeIn(
                    duration: const Duration(milliseconds: 400),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey.shade700,
                      highlightColor: Colors.grey.shade600,
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Card(
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              elevation: 5.0,
                              margin: EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                height: 90,
                              ),
                            ),
                          );
                        },
                        itemCount: 10,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget buildDetailsContent(ClinicDoctor clinicDoctor) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FadeIn(
        duration: Duration(seconds: 1),
        child: Container(
          height: 90,
          margin: const EdgeInsets.symmetric(vertical: 5),
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, 0),
                spreadRadius: 0,
              )
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundImage:
                    CachedNetworkImageProvider(clinicDoctor.imageName!),
              ),
              SizedBox(
                width: 10,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    clinicDoctor.fullName!,
                    style: const TextStyle(fontSize: 16),
                  ),
                  Row(
                    children: [
                      Text(
                        clinicDoctor.userName!,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      IconButton(
                        onPressed: () {
                          print('object');
                          Clipboard.setData(
                              ClipboardData(text: clinicDoctor.userName));
                        },
                        icon: const Icon(
                          Icons.copy,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
