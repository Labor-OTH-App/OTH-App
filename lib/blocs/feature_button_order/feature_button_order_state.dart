
import 'package:equatable/equatable.dart';

abstract class FeatureButtonOrderState extends Equatable {
  const FeatureButtonOrderState();

  @override
  List<Object> get props => [];
}

class FeatureButtonOrderUninitialized extends FeatureButtonOrderState {}

class FeatureButtonOrderLoading extends FeatureButtonOrderState {}

class FeatureButtonOrderLoaded extends FeatureButtonOrderState {
  final List<String> featureStrings;

  const FeatureButtonOrderLoaded(this.featureStrings);

  @override
  List<Object> get props => [featureStrings];
}

class FeatureButtonOrderLoadingError extends FeatureButtonOrderState {}