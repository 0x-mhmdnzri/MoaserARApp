import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moaser_tour/domain/tour.dart';

Map<String, dynamic> _node(
  String id, {
  List<Map<String, dynamic>> hotspots = const [],
  String type = 'equirectangular',
}) => {
  'id': id,
  'title_fa': 'fa $id',
  'title_en': 'en $id',
  'floor': 1,
  'panorama_uri': 'asset:x.jpg',
  'panorama_type': type,
  'initial_yaw': 0,
  'initial_pitch': 0,
  'minimap_position': {'x': 0.5, 'y': 0.5},
  'hotspots': hotspots,
  'artworks': [],
};

String _tour(List<Map<String, dynamic>> nodes, {int schema = 1, String start = 'a'}) =>
    jsonEncode({'schema_version': schema, 'version': 't', 'start_node_id': start, 'nodes': nodes});

void main() {
  test('bundled tour.json parses and links resolve', () {
    final tour = parseTour(File('assets/tour/tour.json').readAsStringSync());
    expect(tour.nodes.length, greaterThanOrEqualTo(3));
    expect(tour.floors, [1, 2]);
    expect(tour.nodes.any((n) => n.panoramaType == PanoramaType.flatPhoto), isTrue);
    expect(tour.node(tour.startNodeId).id, tour.startNodeId);
  });

  test('valid minimal tour', () {
    final t = parseTour(
      _tour([
        _node(
          'a',
          hotspots: [
            {'target_node_id': 'b', 'yaw': 10, 'pitch': -5, 'label': 'to b'},
          ],
        ),
        _node('b', type: 'flat_photo'),
      ]),
    );
    expect(t.node('a').hotspots.single.targetNodeId, 'b');
    expect(t.node('b').panoramaType, PanoramaType.flatPhoto);
    expect(t.node('missing').id, 'a', reason: 'unknown id falls back to start');
  });

  test('corrupt JSON is a TourFormatException', () {
    expect(() => parseTour('{"nodes": ['), throwsA(isA<TourFormatException>()));
    expect(() => parseTour('[]'), throwsA(isA<TourFormatException>()));
  });

  test('broken references and fields are rejected', () {
    expect(
      () => parseTour(
        _tour([
          _node(
            'a',
            hotspots: [
              {'target_node_id': 'nope', 'yaw': 0, 'pitch': 0, 'label': 'x'},
            ],
          ),
        ]),
      ),
      throwsA(isA<TourFormatException>()),
    );
    expect(() => parseTour(_tour([_node('a'), _node('a')])), throwsA(isA<TourFormatException>()));
    expect(() => parseTour(_tour([_node('a')], start: 'z')), throwsA(isA<TourFormatException>()));
    expect(() => parseTour(_tour([_node('a')], schema: 2)), throwsA(isA<TourFormatException>()));
    expect(() => parseTour(_tour([_node('a', type: 'cube')])), throwsA(isA<TourFormatException>()));
    expect(() => parseTour(_tour([])), throwsA(isA<TourFormatException>()));
  });

  test('only open licenses are displayable', () {
    AssetLicense lic(String l) => AssetLicense.fromJson({'id': 'x', 'license': l});
    expect(lic('CC-BY-SA-4.0').displayable, isTrue);
    expect(lic('All rights reserved').displayable, isFalse);
  });
}
