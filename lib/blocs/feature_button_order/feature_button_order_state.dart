import 'package:equatable/equatable.dart';

abstract class FeatureButtonOrderState extends Equatable {
  const FeatureButtonOrderState();

  @override
  List<Object> get props => [];
}

class FeatureButtonOrderUninitialized extends FeatureButtonOrderState {}

class FeatureButtonOrderLoading extends FeatureButtonOrderState {}

class FeatureButtonOrderLoaded extends FeatureButtonOrderState {
  const FeatureButtonOrderLoaded(this._featureStrings);

  final List<String> _featureStrings;

  List<String> get featureStrings => _featureStrings;
}

class FeatureButtonOrderLoadingError extends FeatureButtonOrderState {}
