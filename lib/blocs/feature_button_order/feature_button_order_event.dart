
import 'package:equatable/equatable.dart';

abstract class FeatureButtonOrderEvent extends Equatable {
  const FeatureButtonOrderEvent();

  @override
  List<Object> get props => [];
}

class InitFeatureButtonOrder extends FeatureButtonOrderEvent {}

class UpdateFeatureButtonOrder extends FeatureButtonOrderEvent {
  final List<String> featureStrings;
  const UpdateFeatureButtonOrder(this.featureStrings);
}
