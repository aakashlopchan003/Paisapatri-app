/// Picks a category from the remark.
/// Ported from `categorise` and its rules in parser_v3.py (DEC-26).
library;

import '../entities/direction_result.dart';
import '../parser/remark_parser.dart';

/// The frozen list in docs/data-schema.md. Names must match exactly.
const categories = [
  'Food & Dining', 'Groceries', 'Transport', 'Travel & Tickets', //
  'Entertainment & Leisure', 'Shopping', 'Utilities & Bills',
  'Mobile & Internet', 'Rent/Housing', 'Insurance', 'Loan/EMI/Credit Card',
  'Education', 'Healthcare', 'Government & Taxes', 'Bank Charges & Fees',
  'Cash Withdrawal', 'Other Spending', 'Savings & Investment', 'Salary',
  'Bonus', 'Reward/Cashback', 'Interest', 'Other Income', 'Transfer',
  'Wallet Load', 'Refund/Reversal', 'Uncategorised',
];

class CategoryResult {
  const CategoryResult(this.category, this.rule, {this.reviewReason});

  final String category;

  /// Which rule matched, for checking results.
  final String rule;

  /// Why the user should check it, or null.
  final String? reviewReason;
}

class _Rule {
  _Rule(this.category, String pattern, this.only, this.name)
    : pattern = RegExp(pattern, caseSensitive: false);

  final String category;
  final RegExp pattern;

  /// Null when the rule works for money in and out.
  final MoneyDirection? only;
  final String name;
}

const _in = MoneyDirection.moneyIn;
const _out = MoneyDirection.moneyOut;

/// The first match wins, so the order matters. Groceries comes before Food so
/// that "Bhat Bhateni" is not read as "bhat" (rice).
final _rules = [
  _Rule(
    'Wallet Load',
    r'esewa\s*load|dla_esewa|khalti\s*load|load\s*wallet|wallet\s*load',
    null,
    'wallet-load',
  ),
  _Rule(
    'Cash Withdrawal',
    r'\batm\b|cash\s*(?:wdl|withdraw)|\bwdl\b|mobile\s*cash',
    _out,
    'cash',
  ),
  _Rule('Reward/Cashback', r'reward|cash\s*back', _in, 'reward'),
  _Rule('Refund/Reversal', r'refund|reversal|reversed|\brvsl\b', _in, 'refund'),
  _Rule('Interest', r'interest|\bint\s*(?:cr|pd|paid)\b', _in, 'interest'),
  _Rule(
    'Bank Charges & Fees',
    r'(?:sms|service|annual|card|maintenance)\s+(?:charge|charges|fee|fees)\b',
    _out,
    'bank-charge',
  ),
  _Rule('Transfer', r'\bibft\b|\bft/|fund\s*transfer', null, 'transfer'),
  _Rule(
    'Bonus',
    r'bonus|dashain|tihar|festival|bhatta|allowance|incentive',
    _in,
    'bonus',
  ),
  _Rule('Salary', r'salary|payroll|talab|wages?\b', _in, 'salary'),
  _Rule(
    'Loan/EMI/Credit Card',
    r'\bemi\b|\bloan\b|instal+ment|\bkista\b|credit\s*card|policy\s*loan',
    _out,
    'loan',
  ),
  _Rule(
    'Insurance',
    r'insurance|\bpolicy\b|term\s*life|endowment|premium',
    _out,
    'insurance',
  ),
  _Rule(
    'Savings & Investment',
    r'mero\s*share|\bsip\b|\bbroker|nepse|securities|pension|\bssf\b|sahakari|micro\s*finance|\bdemat\b|\bipo\b',
    _out,
    'invest',
  ),
  _Rule(
    'Government & Taxes',
    r'revenue|\btax\b|\bgovt\b|government|traffic\s*fine|\bfine\b|customs',
    _out,
    'government',
  ),
  _Rule(
    'Education',
    r'school|college|montessori|tuition|\bielts\b|\bpte\b|language\s*test|mero\s*test|e-?learning|\bexam\b',
    _out,
    'education',
  ),
  _Rule(
    'Healthcare',
    r'pharmacy|hospital|clinic|medicine|medical|diagnostic|health\s*care|doctor',
    _out,
    'health',
  ),
  _Rule('Rent/Housing', r'\brent\b|bhada|landlord', _out, 'rent'),
  _Rule(
    'Groceries',
    r'grocery|groceries|bhat\s*bhateni|bhatbhateni|bhateni|saleways|tarkari|sabji|vegetable|kirana|supermarket|\bfruits?\b',
    _out,
    'groceries',
  ),
  _Rule(
    'Food & Dining',
    r'lunch|dinner|breakfast|khaja|khana|\bbhat\b|momo|chiya|\btea\b|coffee|cafe|restaurant|pizza|burger|thakali|dining|\bfood\b|tiffin',
    _out,
    'food',
  ),
  _Rule(
    'Utilities & Bills',
    r'electricity|\bnea\b|khanepani|\bkukl\b|\bwater\b|waste|\btv\b|dish\s*home|simtv|maxtv',
    _out,
    'utilities',
  ),
  _Rule(
    'Mobile & Internet',
    r'top[- ]?up|recharge|data\s*pack|data/voice|internet|wlink|worldlink|vianet|subisu|ncell|\bntc\b|namaste',
    _out,
    'mobile',
  ),
  _Rule(
    'Travel & Tickets',
    r'flight|airlines?|hotel|bus\s*ticket|\bbus\b|booking',
    _out,
    'travel',
  ),
  _Rule(
    'Transport',
    r'\btoll\b|bluebook|pathao|indrive|tootle|fuel|petrol|diesel|taxi|\bride\b',
    _out,
    'transport',
  ),
  _Rule(
    'Entertainment & Leisure',
    r'cable\s*car|\bzoo\b|\bpark\b|movie|cinema|\bevent\b|voting|\bvote\b|\bqfx\b',
    _out,
    'entertainment',
  ),
  _Rule(
    'Shopping',
    r'cosmetic|clothes|clothing|fashion|daraz|shopping',
    _out,
    'shopping',
  ),
];

final _walletFrom = RegExp(
  r'received\s+(?:NPR|Rs)\.?\s*[\d,]+(?:\.\d+)?\s+from\s+(.+?)\s+in your eSewa account',
  caseSensitive: false,
  dotAll: true,
);
final _bankWord = RegExp(
  r'\b(?:bank|bikas|finance|laghubitta|sahakari)\b',
  caseSensitive: false,
);

CategoryResult categorise(
  String text, {
  required String? bank,
  required String? remark,
  required TransactionType? type,
  required MoneyDirection? direction,
}) {
  // Money into eSewa: from a bank it is the user's own money (Wallet Load);
  // from a person it is a Transfer the user confirms once.
  if (bank == 'eSewa' && direction == _in) {
    final sender = _walletFrom.firstMatch(text)?[1] ?? '';
    if (_bankWord.hasMatch(sender)) {
      return const CategoryResult('Wallet Load', 'wallet:from-bank');
    }
    return const CategoryResult(
      'Transfer',
      'wallet:from-person',
      reviewReason:
          'payment from a person: confirm once, then remember the payee',
    );
  }

  // The user's own money moved from their bank into Khalti.
  if (khaltiLoad.hasMatch(text)) {
    return const CategoryResult('Wallet Load', 'wallet:from-bank');
  }

  for (final rule in _rules) {
    if (rule.only == _out && direction == _in) continue;
    if (rule.only == _in && direction == _out) continue;
    if (!rule.pattern.hasMatch(remark ?? '')) continue;
    final unclear = direction == _in && rule.category == 'Transfer';
    return CategoryResult(
      rule.category,
      rule.name,
      reviewReason: unclear
          ? 'credit via transfer: salary, transfer or other income?'
          : null,
    );
  }

  if (type == TransactionType.transfer) {
    return const CategoryResult('Transfer', 'type:transfer');
  }
  return CategoryResult(
    'Uncategorised',
    'none',
    reviewReason: direction == _in
        ? 'income source unclear'
        : 'no keyword matched; ask once',
  );
}
