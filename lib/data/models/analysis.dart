import 'package:cropsec/data/models/produce.dart';
import 'package:cropsec/data/models/user.dart';

class ScamAnalysis {
  final bool isPotentialScam;
  final double confidenceScore;
  final String riskLevel;
  final List<String> indicators;
  final String explanation;
  final List<String> recommendations;
  final String? scamType;

  ScamAnalysis({
    required this.isPotentialScam,
    required this.confidenceScore,
    required this.riskLevel,
    required this.indicators,
    required this.explanation,
    required this.recommendations,
    this.scamType,
  });

  factory ScamAnalysis.fromJson(Map<String, dynamic> json) {
    return ScamAnalysis(
      isPotentialScam: json['isPotentialScam'] ?? false,
      confidenceScore: (json['confidenceScore'] ?? 0).toDouble(),
      riskLevel: json['riskLevel'] ?? 'low',
      indicators: List<String>.from(json['indicators'] ?? []),
      explanation: json['explanation'] ?? '',
      recommendations: List<String>.from(json['recommendations'] ?? []),
      scamType: json['scamType'],
    );
  }
}

class SentimentAnalysis {
  final String sentiment;
  final double sentimentScore;
  final String intent;
  final List<String> topics;
  final bool hasFinancialIntent;
  final bool hasUrgentIntent;

  SentimentAnalysis({
    required this.sentiment,
    required this.sentimentScore,
    required this.intent,
    required this.topics,
    required this.hasFinancialIntent,
    required this.hasUrgentIntent,
  });

  factory SentimentAnalysis.fromJson(Map<String, dynamic> json) {
    return SentimentAnalysis(
      sentiment: json['sentiment'] ?? 'neutral',
      sentimentScore: (json['sentimentScore'] ?? 0).toDouble(),
      intent: json['intent'] ?? 'unknown',
      topics: List<String>.from(json['topics'] ?? []),
      hasFinancialIntent: json['hasFinancialIntent'] ?? false,
      hasUrgentIntent: json['hasUrgentIntent'] ?? false,
    );
  }
}

class PredictiveAnalysis {
  final String riskProfile;
  final List<String> predictedThreats;
  final List<String> preventionTips;
  final double confidenceScore;
  final String nextBestAction;
  final List<String> monitoringSuggestions;

  PredictiveAnalysis({
    required this.riskProfile,
    required this.predictedThreats,
    required this.preventionTips,
    required this.confidenceScore,
    required this.nextBestAction,
    required this.monitoringSuggestions,
  });

  factory PredictiveAnalysis.fromJson(Map<String, dynamic> json) {
    return PredictiveAnalysis(
      riskProfile: json['riskProfile'] ?? 'medium',
      predictedThreats: List<String>.from(json['predictedThreats'] ?? []),
      preventionTips: List<String>.from(json['preventionTips'] ?? []),
      confidenceScore: (json['confidenceScore'] ?? 50).toDouble(),
      nextBestAction: json['nextBestAction'] ?? '',
      monitoringSuggestions: List<String>.from(json['monitoringSuggestions'] ?? []),
    );
  }
}

class ChatAnalysis {
  final bool isSuspicious;
  final double riskScore;
  final List<String> suspiciousPatterns;
  final String sentiment;
  final String recommendedAction;
  final String analysis;

  ChatAnalysis({
    required this.isSuspicious,
    required this.riskScore,
    required this.suspiciousPatterns,
    required this.sentiment,
    required this.recommendedAction,
    required this.analysis,
  });

  factory ChatAnalysis.fromJson(Map<String, dynamic> json) {
    return ChatAnalysis(
      isSuspicious: json['isSuspicious'] ?? false,
      riskScore: (json['riskScore'] ?? 0).toDouble(),
      suspiciousPatterns: List<String>.from(json['suspiciousPatterns'] ?? []),
      sentiment: json['sentiment'] ?? 'normal',
      recommendedAction: json['recommendedAction'] ?? 'allow',
      analysis: json['analysis'] ?? '',
    );
  }
}

class MarketInsights {
  final String marketTrend;
  final String demandOutlook;
  final String priceForecast;
  final List<String> keyDrivers;
  final List<String> risks;
  final List<String> opportunities;
  final String recommendation;

  MarketInsights({
    required this.marketTrend,
    required this.demandOutlook,
    required this.priceForecast,
    required this.keyDrivers,
    required this.risks,
    required this.opportunities,
    required this.recommendation,
  });

  factory MarketInsights.fromJson(Map<String, dynamic> json) {
    return MarketInsights(
      marketTrend: json['marketTrend'] ?? 'neutral',
      demandOutlook: json['demandOutlook'] ?? 'medium',
      priceForecast: json['priceForecast'] ?? 'stable',
      keyDrivers: List<String>.from(json['keyDrivers'] ?? []),
      risks: List<String>.from(json['risks'] ?? []),
      opportunities: List<String>.from(json['opportunities'] ?? []),
      recommendation: json['recommendation'] ?? '',
    );
  }
}

class PricePrediction {
  final String id;
  final String produceName;
  final String category;
  final String city;
  final String state;
  final String country;
  final double currentPrice;
  final double predictedPrice;
  final double confidenceScore;
  final DateTime predictionDate;
  final DateTime predictedForDate;
  final String? season;
  final String? demandTrend;
  final String? supplyTrend;
  final double? weatherImpact;
  final Map<String, dynamic>? marketTrends;
  final Map<String, dynamic>? historicalData;
  final Map<String, dynamic>? analysisResult;
  final String? reasoning;
  final DateTime createdAt;

  PricePrediction({
    required this.id,
    required this.produceName,
    required this.category,
    required this.city,
    required this.state,
    required this.country,
    required this.currentPrice,
    required this.predictedPrice,
    required this.confidenceScore,
    required this.predictionDate,
    required this.predictedForDate,
    this.season,
    this.demandTrend,
    this.supplyTrend,
    this.weatherImpact,
    this.marketTrends,
    this.historicalData,
    this.analysisResult,
    this.reasoning,
    required this.createdAt,
  });

  factory PricePrediction.fromJson(Map<String, dynamic> json) {
    return PricePrediction(
      id: json['id'],
      produceName: json['produceName'],
      category: json['category'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      currentPrice: json['currentPrice']?.toDouble(),
      predictedPrice: json['predictedPrice']?.toDouble(),
      confidenceScore: json['confidenceScore']?.toDouble(),
      predictionDate: DateTime.parse(json['predictionDate']),
      predictedForDate: DateTime.parse(json['predictedForDate']),
      season: json['season'],
      demandTrend: json['demandTrend'],
      supplyTrend: json['supplyTrend'],
      weatherImpact: json['weatherImpact']?.toDouble(),
      marketTrends: json['marketTrends'],
      historicalData: json['historicalData'],
      analysisResult: json['analysisResult'],
      reasoning: json['reasoning'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class MarketTrend {
  final String id;
  final String produceName;
  final String category;
  final String region;
  final double currentPrice;
  final double avgPrice;
  final double minPrice;
  final double maxPrice;
  final double priceChange;
  final String demandLevel;
  final String supplyLevel;
  final String trend;
  final Map<String, dynamic>? factors;
  final Map<String, dynamic>? prediction;
  final DateTime date;
  final DateTime createdAt;

  MarketTrend({
    required this.id,
    required this.produceName,
    required this.category,
    required this.region,
    required this.currentPrice,
    required this.avgPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.priceChange,
    required this.demandLevel,
    required this.supplyLevel,
    required this.trend,
    this.factors,
    this.prediction,
    required this.date,
    required this.createdAt,
  });

  factory MarketTrend.fromJson(Map<String, dynamic> json) {
    return MarketTrend(
      id: json['id'],
      produceName: json['produceName'],
      category: json['category'],
      region: json['region'],
      currentPrice: json['currentPrice']?.toDouble(),
      avgPrice: json['avgPrice']?.toDouble(),
      minPrice: json['minPrice']?.toDouble(),
      maxPrice: json['maxPrice']?.toDouble(),
      priceChange: json['priceChange']?.toDouble(),
      demandLevel: json['demandLevel'] ?? 'MEDIUM',
      supplyLevel: json['supplyLevel'] ?? 'MEDIUM',
      trend: json['trend'] ?? 'STABLE',
      factors: json['factors'],
      prediction: json['prediction'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class PriceReport {
  final Produce produce;
  final PricePrediction prediction;
  final List<MarketTrend> marketTrends;
  final String recommendation;

  PriceReport({
    required this.produce,
    required this.prediction,
    required this.marketTrends,
    required this.recommendation,
  });

  factory PriceReport.fromJson(Map<String, dynamic> json) {
    return PriceReport(
      produce: Produce.fromJson(json['produce']),
      prediction: PricePrediction.fromJson(json['prediction']),
      marketTrends: (json['marketTrends'] as List)
          .map((item) => MarketTrend.fromJson(item))
          .toList(),
      recommendation: json['recommendation'] ?? '',
    );
  }
}

class ScamStatistics {
  final String period;
  final int totalReports;
  final int resolvedReports;
  final double resolutionRate;
  final int highRiskReports;
  final Map<String, int> flaggedContent;
  final List<Map<String, dynamic>> topScamTypes;
  final List<Map<String, dynamic>> userRiskDistribution;
  final Map<String, dynamic> aiEffectiveness;

  ScamStatistics({
    required this.period,
    required this.totalReports,
    required this.resolvedReports,
    required this.resolutionRate,
    required this.highRiskReports,
    required this.flaggedContent,
    required this.topScamTypes,
    required this.userRiskDistribution,
    required this.aiEffectiveness,
  });

  factory ScamStatistics.fromJson(Map<String, dynamic> json) {
    return ScamStatistics(
      period: json['period'],
      totalReports: json['totalReports'] ?? 0,
      resolvedReports: json['resolvedReports'] ?? 0,
      resolutionRate: (json['resolutionRate'] ?? 0).toDouble(),
      highRiskReports: json['highRiskReports'] ?? 0,
      flaggedContent: Map<String, int>.from(json['flaggedContent'] ?? {}),
      topScamTypes: List<Map<String, dynamic>>.from(json['topScamTypes'] ?? []),
      userRiskDistribution: List<Map<String, dynamic>>.from(
          json['userRiskDistribution'] ?? []),
      aiEffectiveness: Map<String, dynamic>.from(
          json['aiEffectiveness'] ?? {}),
    );
  }
}

class UserRiskAnalysis {
  final User user;
  final Map<String, dynamic> activitySummary;
  final ScamAnalysis scamAnalysis;
  final List<String> recommendations;

  UserRiskAnalysis({
    required this.user,
    required this.activitySummary,
    required this.scamAnalysis,
    required this.recommendations,
  });

  factory UserRiskAnalysis.fromJson(Map<String, dynamic> json) {
    return UserRiskAnalysis(
      user: User.fromJson(json['user']),
      activitySummary: Map<String, dynamic>.from(json['activitySummary'] ?? {}),
      scamAnalysis: ScamAnalysis.fromJson(json['scamAnalysis']),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}