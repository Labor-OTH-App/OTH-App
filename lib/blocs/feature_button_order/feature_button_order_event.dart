import 'package:equatable/equatable.dart';

abstract class FeatureButtonOrderEvent extends Equatable {
  const FeatureButtonOrderEvent();

  @override
  List<Object> get props => [];
}

class InitFeatureButtonOrder extends FeatureButtonOrderEvent {}

class UpdateFeatureButtonOrder extends FeatureButtonOrderEvent {
  const UpdateFeatureButtonOrder(this.featureStrings);

  final List<String> featureStrings;

  @override
  List<Object> get props => [featureStrings];
}
