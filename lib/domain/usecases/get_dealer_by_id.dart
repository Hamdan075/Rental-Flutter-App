import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';

class GetDealerById {
  final UserRepository repository;
  GetDealerById(this.repository);

  Future<Dealer> call(String dealerId) async {
    return await repository.fetchDealerById(dealerId);
  }
}