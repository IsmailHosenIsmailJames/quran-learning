// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:quran_learning/src/core/services/standalone_qaida_host_bridge.dart'
    as _i855;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart'
    as _i539;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart'
    as _i518;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_remote_ds.dart'
    as _i242;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart'
    as _i760;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart'
    as _i215;
import 'package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart'
    as _i616;
import 'package:quran_learning/src/features/qaida/data/datasources/storage/cloudflare_r2_audio_uploader.dart'
    as _i888;
import 'package:quran_learning/src/features/qaida/data/datasources/storage/qaida_audio_uploader.dart'
    as _i820;
import 'package:quran_learning/src/features/qaida/data/repositories/qaida_admin_repository_impl.dart'
    as _i986;
import 'package:quran_learning/src/features/qaida/data/repositories/qaida_repository_impl.dart'
    as _i368;
import 'package:quran_learning/src/features/qaida/data/services/google_teacher_auth_service.dart'
    as _i956;
import 'package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart'
    as _i301;
import 'package:quran_learning/src/features/qaida/data/services/quiz_sound_effects_service.dart'
    as _i394;
import 'package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart'
    as _i803;
import 'package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart'
    as _i393;
import 'package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart'
    as _i826;
import 'package:quran_learning/src/features/qaida/domain/usecases/check_qaida_admin_usecase.dart'
    as _i258;
import 'package:quran_learning/src/features/qaida/domain/usecases/download_qaida_lesson_usecase.dart'
    as _i887;
import 'package:quran_learning/src/features/qaida/domain/usecases/get_lesson_detail_usecase.dart'
    as _i253;
import 'package:quran_learning/src/features/qaida/domain/usecases/get_qaida_tracks_usecase.dart'
    as _i275;
import 'package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart'
    as _i904;
import 'package:quran_learning/src/features/qaida/domain/usecases/upload_qaida_item_audio_usecase.dart'
    as _i260;
import 'package:quran_learning/src/features/qaida/domain/usecases/watch_audio_manifest_usecase.dart'
    as _i644;
import 'package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart'
    as _i840;
import 'package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart'
    as _i562;
import 'package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_cubit.dart'
    as _i320;
import 'package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart'
    as _i295;
import 'package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_cubit.dart'
    as _i254;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i539.QaidaAudioCacheDataSource>(
        () => _i539.QaidaAudioCacheDataSource());
    gh.lazySingleton<_i518.QaidaCurriculumLocalDataSource>(
        () => _i518.QaidaCurriculumLocalDataSource());
    gh.lazySingleton<_i760.QaidaManifestRemoteDataSource>(
        () => _i760.QaidaManifestRemoteDataSource());
    gh.lazySingleton<_i215.QaidaProgressHiveDataSource>(
        () => _i215.QaidaProgressHiveDataSource());
    gh.lazySingleton<_i616.QaidaTeacherLocalDataSource>(
        () => _i616.QaidaTeacherLocalDataSource());
    gh.lazySingleton<_i242.QaidaCurriculumRemoteDataSource>(() =>
        _i242.QaidaCurriculumRemoteDataSource(
            gh<_i215.QaidaProgressHiveDataSource>()));
    gh.lazySingleton<_i394.QuizSoundEffectsService>(() =>
        _i394.QuizSoundEffectsService(gh<_i215.QaidaProgressHiveDataSource>()));
    gh.lazySingleton<_i803.QaidaHostBridge>(() =>
        _i855.StandaloneQaidaHostBridge(
            gh<_i215.QaidaProgressHiveDataSource>()));
    gh.lazySingleton<_i301.QaidaAudioEngine>(() => _i301.QaidaAudioEngine(
          gh<_i803.QaidaHostBridge>(),
          gh<_i539.QaidaAudioCacheDataSource>(),
        ));
    gh.lazySingleton<_i820.IQaidaAudioUploader>(
        () => _i888.CloudflareR2AudioUploader(
              gh<_i803.QaidaHostBridge>(),
              gh<_i215.QaidaProgressHiveDataSource>(),
            ));
    gh.lazySingleton<_i826.IQaidaRepository>(() => _i368.QaidaRepositoryImpl(
          gh<_i518.QaidaCurriculumLocalDataSource>(),
          gh<_i242.QaidaCurriculumRemoteDataSource>(),
          gh<_i215.QaidaProgressHiveDataSource>(),
          gh<_i760.QaidaManifestRemoteDataSource>(),
          gh<_i539.QaidaAudioCacheDataSource>(),
          gh<_i301.QaidaAudioEngine>(),
        ));
    gh.lazySingleton<_i393.IQaidaAdminRepository>(
        () => _i986.QaidaAdminRepositoryImpl(
              gh<_i803.QaidaHostBridge>(),
              gh<_i760.QaidaManifestRemoteDataSource>(),
              gh<_i820.IQaidaAudioUploader>(),
              gh<_i539.QaidaAudioCacheDataSource>(),
              gh<_i215.QaidaProgressHiveDataSource>(),
            ));
    gh.lazySingleton<_i887.DownloadQaidaLessonUseCase>(
        () => _i887.DownloadQaidaLessonUseCase(gh<_i826.IQaidaRepository>()));
    gh.lazySingleton<_i253.GetLessonDetailUseCase>(
        () => _i253.GetLessonDetailUseCase(gh<_i826.IQaidaRepository>()));
    gh.lazySingleton<_i275.GetQaidaTracksUseCase>(
        () => _i275.GetQaidaTracksUseCase(gh<_i826.IQaidaRepository>()));
    gh.lazySingleton<_i904.SaveLessonProgressUseCase>(
        () => _i904.SaveLessonProgressUseCase(gh<_i826.IQaidaRepository>()));
    gh.lazySingleton<_i644.WatchAudioManifestUseCase>(
        () => _i644.WatchAudioManifestUseCase(gh<_i826.IQaidaRepository>()));
    gh.factory<_i254.QaidaQuizCubit>(() => _i254.QaidaQuizCubit(
          gh<_i301.QaidaAudioEngine>(),
          gh<_i904.SaveLessonProgressUseCase>(),
          gh<_i215.QaidaProgressHiveDataSource>(),
          gh<_i394.QuizSoundEffectsService>(),
        ));
    gh.lazySingleton<_i956.GoogleTeacherAuthService>(
        () => _i956.GoogleTeacherAuthService(
              gh<_i760.QaidaManifestRemoteDataSource>(),
              gh<_i215.QaidaProgressHiveDataSource>(),
              gh<_i803.QaidaHostBridge>(),
            ));
    gh.factory<_i295.QaidaLessonCubit>(() => _i295.QaidaLessonCubit(
          gh<_i826.IQaidaRepository>(),
          gh<_i301.QaidaAudioEngine>(),
          gh<_i904.SaveLessonProgressUseCase>(),
          gh<_i887.DownloadQaidaLessonUseCase>(),
          gh<_i215.QaidaProgressHiveDataSource>(),
          gh<_i760.QaidaManifestRemoteDataSource>(),
        ));
    gh.lazySingleton<_i840.AppPreferencesCubit>(() => _i840.AppPreferencesCubit(
          gh<_i215.QaidaProgressHiveDataSource>(),
          gh<_i301.QaidaAudioEngine>(),
        ));
    gh.lazySingleton<_i258.CheckQaidaAdminUseCase>(
        () => _i258.CheckQaidaAdminUseCase(gh<_i393.IQaidaAdminRepository>()));
    gh.lazySingleton<_i260.UploadQaidaItemAudioUseCase>(() =>
        _i260.UploadQaidaItemAudioUseCase(gh<_i393.IQaidaAdminRepository>()));
    gh.factory<_i320.QaidaHomeCubit>(() => _i320.QaidaHomeCubit(
          gh<_i275.GetQaidaTracksUseCase>(),
          gh<_i253.GetLessonDetailUseCase>(),
          gh<_i826.IQaidaRepository>(),
          gh<_i215.QaidaProgressHiveDataSource>(),
          gh<_i539.QaidaAudioCacheDataSource>(),
          gh<_i760.QaidaManifestRemoteDataSource>(),
        ));
    gh.factory<_i562.QaidaAdminCubit>(() => _i562.QaidaAdminCubit(
          gh<_i258.CheckQaidaAdminUseCase>(),
          gh<_i260.UploadQaidaItemAudioUseCase>(),
          gh<_i393.IQaidaAdminRepository>(),
          gh<_i826.IQaidaRepository>(),
        ));
    return this;
  }
}
