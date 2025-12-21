import 'package:car_rent/data/models/dealer.dart';
import 'package:car_rent/presentation/bloc/dealer_bloc.dart';
import 'package:car_rent/presentation/pages/dealer_car_collection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DealerListScreen extends StatefulWidget {
  const DealerListScreen({super.key});

  @override
  State<DealerListScreen> createState() => _DealerListScreenState();
}

class _DealerListScreenState extends State<DealerListScreen> {
  static const Color primaryDark = Color(0xff2C2B34);
  static const Color cardDark = Color(0xff3A3942);

  // We keep initState clean, as dispatching here only happens on first creation.
  @override
  void initState() {
    super.initState();
    // Dispatching here ensures initial load
    context.read<DealerBloc>().add(LoadAllDealers());
  }

  // --- CRITICAL FIX: Implement didChangeDependencies for reload on back navigation ---
  // This method runs when the screen is navigated back to and ensures the data is fresh.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Check the current state of the Bloc. If it's anything but DealersLoaded,
    // it means the state was changed by another screen, so we reload.
    final blocState = context.read<DealerBloc>().state;
    if (blocState is! DealersLoaded) {
      context.read<DealerBloc>().add(LoadAllDealers());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      appBar: AppBar(
        title: const Text(
          'Select a Car Dealer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<DealerBloc, DealerState>(
          builder: (context, state){
            // Ensure we only show the progress indicator for states expected by this screen
            if(state is DealerLoading && (context.read<DealerBloc>().state is! DealersLoaded)){
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }

            if(state is DealersLoaded){
              return ListView.builder(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                itemCount: state.dealers.length,
                itemBuilder: (context, index) {
                  final dealer = state.dealers[index];
                  return DealerListTile(dealer: dealer);
                },
              );
            }
            else if(state is DealerError){
              return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
            }

            // If the state is not loaded (e.g., it's DealerCarsLoaded from the previous screen),
            // we show a temporary loading indicator while didChangeDependencies handles the reload.
            // If the dealers list is truly empty, we will hit the LoadAllDealers again.
            return const Center(child: CircularProgressIndicator(color: Colors.white));

          }
      ),
    );
  }
}

// The DealerListTile remains the same
class DealerListTile extends StatelessWidget {
  final Dealer dealer;
  const DealerListTile({super.key, required this.dealer});

  static const Color cardDark = Color(0xff3A3942);

  @override
  Widget build(BuildContext context) {
    final ImageProvider profileImage = dealer.profileImagePath.startsWith('http')
        ? NetworkImage(dealer.profileImagePath) as ImageProvider
        : AssetImage(dealer.profileImagePath);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        leading: CircleAvatar(
          radius: 28,
          backgroundImage: profileImage,
          backgroundColor: Colors.white12,
        ),

        title: Text(
          dealer.shopName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.white,
          ),
        ),

        subtitle: Text(
          dealer.shopAddress,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.white54,
        ),

        onTap: () {
          // Navigate to the screen showing this dealer's car collection
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => DealerCarCollectionScreen(dealer: dealer)));
        },
      ),
    );
  }
}