import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';

class SaveDealerProfile {
  final UserRepository repository;
  SaveDealerProfile(this.repository);

  Future<void> call(Dealer dealer) async{
    return await repository.saveDealerProfile(dealer);
  }
}