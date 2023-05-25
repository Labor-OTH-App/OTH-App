import 'package:equatable/equatable.dart';

abstract class FeatureButtonOrderEvent extends Equatable {
  const FeatureButtonOrderEvent();

  @override
  List<Object> get props => [];
}

class InitFeatureButtonOrder extends FeatureButtonOrderEvent {}

class UpdateFeatureButtonOrder extends FeatureButtonOrderEvent {
  const UpdateFeatureButtonOrder(this._featureStrings);

  final List<String> _featureStrings;

  List<String> get featureStrings => _featureStrings;
}
