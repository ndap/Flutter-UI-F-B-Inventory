import 'user.dart';
import 'item.dart';

class Waste {
  final String wasteId;
  final String wasteDate;
  final String remarks;
  final User createdBy;
  final String? approvedAmBy;
  final String? approvedAmAt;
  final String? approvedAccBy;
  final String? approvedAccAt;
  final String? rejectedById;
  final String? rejectedAt;
  final String? rejectedReason;
  final List<WasteDetail> wasteDetails;
  final String createdAt;
  final String updatedAt;

  Waste({
    required this.wasteId,
    required this.wasteDate,
    required this.remarks,
    required this.createdBy,
    this.approvedAmBy,
    this.approvedAmAt,
    this.approvedAccBy,
    this.approvedAccAt,
    this.rejectedById,
    this.rejectedAt,
    this.rejectedReason,
    required this.wasteDetails,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Waste.fromJson(Map<String, dynamic> json) {
    return Waste(
      wasteId: json['waste_id'] ?? '',
      wasteDate: json['waste_date'] ?? '',
      remarks: json['remarks'] ?? '',
      createdBy: User.fromJson(json['created_by'] ?? {}),
      approvedAmBy: json['approved_am_by'],
      approvedAmAt: json['approved_am_at'],
      approvedAccBy: json['approved_acc_by'],
      approvedAccAt: json['approved_acc_at'],
      rejectedById: json['rejected_by_id'],
      rejectedAt: json['rejected_at'],
      rejectedReason: json['rejected_reason'],
      wasteDetails: (json['waste_details'] ?? json['waste_detail'] is List)
        ? (json['waste_details'] ?? json['waste_detail'])
            .map<WasteDetail>((e) => WasteDetail.fromJson(e))
            .toList()
        : json['waste_detail'] != null
            ? [WasteDetail.fromJson(json['waste_detail'])]
            : [],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'waste_id': wasteId,
      'waste_date': wasteDate,
      'remarks': remarks,
      'created_by': createdBy.toJson(),
      'approved_am_by': approvedAmBy,
      'approved_am_at': approvedAmAt,
      'approved_acc_by': approvedAccBy,
      'approved_acc_at': approvedAccAt,
      'rejected_by_id': rejectedById,
      'rejected_at': rejectedAt,
      'rejected_reason': rejectedReason,
      'waste_detail': wasteDetails.map((e) => e.toJson()).toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  String get status {
    if (rejectedById != null) {
      return 'rejected';
    }
    if (approvedAccBy != null && approvedAmBy != null) {
      return 'approved';
    }
    if (approvedAmBy != null) {
      return 'approved_area_manager';
    }
    return 'pending';
  }
}

class WasteDetail {
  final String wasteDetailId;
  final String wasteId;
  final ItemModel item;
  final String quantity;
  final WasteReason? wasteReason;

  WasteDetail({
    required this.wasteDetailId,
    required this.wasteId,
    required this.item,
    required this.quantity,
    this.wasteReason,
  });

  factory WasteDetail.fromJson(Map<String, dynamic> json) {
    return WasteDetail(
      wasteDetailId: json['waste_detail_id'] ?? '',
      wasteId: json['waste_id'] ?? '',
      item: ItemModel.fromJson(json['item_id'] ?? {}),
      quantity: json['quantity']?.toString() ?? '',
      wasteReason: json['waste_reason'] != null
          ? WasteReason.fromJson(json['waste_reason'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'waste_detail_id': wasteDetailId,
      'waste_id': wasteId,
      'item_id': item.toJson(),
      'quantity': quantity,
      'waste_reason': wasteReason?.toJson(),
    };
  }
}

class WasteReason {
  final String wasteReasonId;
  final String wasteName;
  final String isActive;
  final String createdBy;
  final String? updatedBy;

  WasteReason({
    required this.wasteReasonId,
    required this.wasteName,
    required this.isActive,
    required this.createdBy,
    this.updatedBy,
  });

  factory WasteReason.fromJson(Map<String, dynamic> json) {
    return WasteReason(
      wasteReasonId: json['waste_reason_id'] ?? '',
      wasteName: json['waste_name'] ?? '',
      isActive: json['isActive']?.toString() ?? json['is_active']?.toString() ?? '',
      createdBy: json['created_by'] ?? '',
      updatedBy: json['updated_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'waste_reason_id': wasteReasonId,
      'waste_name': wasteName,
      'is_active': isActive,
      'created_by': createdBy,
      'updated_by': updatedBy,
    };
  }
}
