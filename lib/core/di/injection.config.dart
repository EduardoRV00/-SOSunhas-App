// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:sosunhas/core/di/register_module.dart' as _i592;
import 'package:sosunhas/core/services/example_service.dart' as _i59;
import 'package:sosunhas/features/auth/data/auth_repository.dart'
    as _i229;
import 'package:sosunhas/features/auth/presentation/cubit/auth_cubit.dart'
    as _i754;
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i59.ExampleService>(() => _i59.ExampleService());
    gh.lazySingleton<_i229.AuthRepository>(
      () => _i229.AuthRepository(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.factory<_i754.AuthCubit>(
      () => _i754.AuthCubit(gh<_i229.AuthRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i592.RegisterModule {}
