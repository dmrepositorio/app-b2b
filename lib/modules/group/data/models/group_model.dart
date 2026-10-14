// Project imports:
import 'package:app_jspecas/modules/group/domain/entities/group.dart';

class GroupModel extends Group {
  const GroupModel({
    required String id,
    required String groupParentId,
    required String name,
  }) : super(
          id: id,
          groupParentId: groupParentId,
          name: name,
        );

  factory GroupModel.fromJson({required Map<String, dynamic> json}) {
    return GroupModel(
      id: json['codgrupoprod'],
      groupParentId: json['codgrupai'],
      name: json['descrgrupoprod'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codgrupoprod': id,
      'codgrupai': groupParentId,
      'descrgrupoprod': name,
    };
  }
}
