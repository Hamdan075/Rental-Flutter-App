import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/domain/repositories/user_repository.dart';

class GetDealers {
  final UserRepository repository;
  GetDealers(this.repository);

  Future<List<Dealer>> call() async{
    return await repository.getDealers();
  }
}