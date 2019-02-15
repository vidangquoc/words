class Gambler
  
  def initialize
    @dealer_balance = @dealer_initial_balance = @dealer_min_balance = @dealer_max_balance = 10000
    @player_balance = @player_initial_balance = @player_min_balance = @player_max_balance = 1000000
    @max_turn = 1000000
    @bet_amount = 100
    @win_change = 49
    @payout = 2.01

    @result = :unknown
    @play_turn = 0
    @max_losing_trek = 0
  end
  
  def self.play_series
    
    dealer_loses = 0
    player_loses = 0
    
    10.times do
      result = Gambler.new.play
      if result == :dealer_lose
        dealer_loses += 1
      elsif result == :player_lose
        player_loses
      end
    end
    
    puts "DEALER LOSES: " + dealer_loses.to_s
    puts "PLAYER LOSES: " + player_loses.to_s
    
  end
  
  def self.play
    game = Gambler.new
    game.play
    game.show_result
  end
  
  def play
    
    result = :unknown;
    losing_trek = 0;
    
    @max_turn.times do |turn|
      
      @play_turn = turn
      
      @result = check_balances
      if @result == :player_lose || @result == :dealer_lose
        break
      end
             
      toss_result = toss()
      
      if toss_result == :win
        losing_trek = 0
      else
        losing_trek += 1
        if losing_trek  > @max_losing_trek
          @max_losing_trek = losing_trek
        end
      end
      
      if toss_result == :win 
        @player_balance += @bet_amount*(@payout - 1)
        @dealer_balance -= @bet_amount*(@payout - 1)
      else
        @player_balance -= @bet_amount
        @dealer_balance += @bet_amount
      end
      
    end
    
    return @result
    
  end
  
  def show_result
    if @result == :player_lose
      puts "PLAYER LOSE"
    elsif @result == :dealer_lose
      puts "DEALER LOSE"
    end
    puts "PLAYER MAX WIN: " + (@player_max_balance - @player_initial_balance).to_s
    puts "PLAYER RESULT: " + (@player_balance - @player_initial_balance).to_s
    puts "TOTAL: " + (@player_balance + @dealer_balance).to_s
  end
  
  private
  
  def toss
    @seed_numbers ||= (1..100).to_a
    if @seed_numbers.sample <= @win_change
      return :win;
    else
      return :lose
    end
  end
  
  def check_balances
    
    if @player_balance < @player_min_balance
      @player_min_balance = @player_balance
    end
    
    if @player_balance > @player_max_balance
      @player_max_balance = @player_balance
    end
    
    if @player_balance < @bet_amount
      return :player_lose
    end
      
    if @dealer_balance < 0
      return :dealer_lose
    end
    
    return :no_one_lose
    
  end
  
end