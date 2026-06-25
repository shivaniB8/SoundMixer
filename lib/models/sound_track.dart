import 'package:flutter/material.dart';

class SoundTrack {
  final String id;
  final String name;
  final String emoji;
  final String assetPath;
  final Color color;

  const SoundTrack({
    required this.id,
    required this.name,
    required this.emoji,
    required this.assetPath,
    required this.color,
  });
}

const List<SoundTrack> kSoundTracks = [
  SoundTrack(
    id: 'rain',
    name: 'Rain',
    emoji: '🌧️',
    assetPath: 'assets/sounds/rain.mp3',
    color: Color(0xFF1976D2), // deep royal blue
  ),
  SoundTrack(
    id: 'autumn',
    name: 'Autumn',
    emoji: '🍂',
    assetPath: 'assets/sounds/autumn.mp3',
    color: Color(0xFFFF8F00), // warm golden amber
  ),
  SoundTrack(
    id: 'ocean',
    name: 'Ocean',
    emoji: '🌊',
    assetPath: 'assets/sounds/ocean.mp3',
    color: Color(0xFF00897B), // deep teal
  ),
  SoundTrack(
    id: 'fire',
    name: 'Fire',
    emoji: '🔥',
    assetPath: 'assets/sounds/fire.mp3',
    color: Color(0xFFC62828), // deep crimson red
  ),
  SoundTrack(
    id: 'forest',
    name: 'Forest',
    emoji: '🌲',
    assetPath: 'assets/sounds/forest.mp3',
    color: Color(0xFF2E7D32), // dark forest green
  ),
  SoundTrack(
    id: 'cafe',
    name: 'Café',
    emoji: '☕',
    assetPath: 'assets/sounds/cafe.mp3',
    color: Color(0xFF795548), // warm coffee brown
  ),
  SoundTrack(
    id: 'wind',
    name: 'Wind',
    emoji: '🌬️',
    assetPath: 'assets/sounds/wind.mp3',
    color: Color(0xFF29B6F6), // bright sky blue
  ),
  SoundTrack(
    id: 'night',
    name: 'Night',
    emoji: '🦗',
    assetPath: 'assets/sounds/night.mp3',
    color: Color(0xFF283593), // midnight indigo
  ),
  SoundTrack(
    id: 'fan',
    name: 'Fan',
    emoji: '🌀',
    assetPath: 'assets/sounds/fan.mp3',
    color: Color(0xFF546E7A), // steel grey-blue
  ),
  SoundTrack(
    id: 'birds',
    name: 'Birds',
    emoji: '🐦',
    assetPath: 'assets/sounds/birds.mp3',
    color: Color(0xFF9CCC65), // light spring green
  ),
];
