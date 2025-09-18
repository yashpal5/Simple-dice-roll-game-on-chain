module MyModule::DiceGame {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::timestamp;

    /// Struct representing a dice game house
    struct DiceHouse has store, key {
        house_balance: u64,     // House's current balance
        total_games: u64,       // Total games played
    }

    /// Initialize the dice game house with initial balance
    public fun create_dice_house(house_owner: &signer, initial_balance: u64) {
        // Create the dice house resource
        let dice_house = DiceHouse {
            house_balance: initial_balance,
            total_games: 0,
        };
        
        // Deposit initial balance to house
        let house_deposit = coin::withdraw<AptosCoin>(house_owner, initial_balance);
        coin::deposit<AptosCoin>(signer::address_of(house_owner), house_deposit);
        
        // Move the dice house resource to the owner's account
        move_to(house_owner, dice_house);
    }

    /// Play dice game - player bets and rolls dice
    public fun play_dice(player: &signer, house_address: address, bet_amount: u64, guess: u8) 
    acquires DiceHouse {
        // Validate inputs
        assert!(guess >= 1 && guess <= 6, 1);  // Valid dice number
        assert!(bet_amount > 0, 2);            // Valid bet amount
        
        let dice_house = borrow_global_mut<DiceHouse>(house_address);
        
        // Generate dice result using timestamp (pseudo-random 1-6)
        let current_time = timestamp::now_microseconds();
        let dice_result = ((current_time % 6) as u8) + 1;
        
        let player_address = signer::address_of(player);
        
        if (dice_result == guess) {
            // Player wins - get 4x payout
            let payout = bet_amount * 4;
            assert!(dice_house.house_balance >= payout, 3); // Check house has funds
            
            // Player collects bet + winnings, house pays from balance
            dice_house.house_balance = dice_house.house_balance - bet_amount;
        } else {
            // Player loses - house takes bet
            let player_bet = coin::withdraw<AptosCoin>(player, bet_amount);
            coin::deposit<AptosCoin>(house_address, player_bet);
            
            dice_house.house_balance = dice_house.house_balance + bet_amount;
        };
        
        // Update game counter
        dice_house.total_games = dice_house.total_games + 1;
    }
}