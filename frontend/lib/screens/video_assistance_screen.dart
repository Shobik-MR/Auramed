import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class VideoAssistanceScreen extends StatefulWidget {
  final String emergencyType;

  const VideoAssistanceScreen({
    super.key,
    required this.emergencyType,
  });

  @override
  State<VideoAssistanceScreen> createState() => _VideoAssistanceScreenState();
}

class _VideoAssistanceScreenState extends State<VideoAssistanceScreen> {
  RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  MediaStream? _localStream;
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _isCameraOn = true;
  bool _isMicOn = true;

  @override
  void initState() {
    super.initState();
    _initializeRenderers();
    _startLocalStream();
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _localStream?.dispose();
    super.dispose();
  }

  Future<void> _initializeRenderers() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
  }

  Future<void> _startLocalStream() async {
    try {
      final stream = await navigator.mediaDevices.getUserMedia({
        'video': {'facingMode': 'user'},
        'audio': true,
      });
      
      setState(() {
        _localStream = stream;
        _localRenderer.srcObject = stream;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera access error: $e')),
      );
    }
  }

  void _toggleCamera() {
    if (_localStream != null) {
      final videoTrack = _localStream!.getVideoTracks().first;
      videoTrack.enabled = !videoTrack.enabled;
      setState(() => _isCameraOn = videoTrack.enabled);
    }
  }

  void _toggleMicrophone() {
    if (_localStream != null) {
      final audioTrack = _localStream!.getAudioTracks().first;
      audioTrack.enabled = !audioTrack.enabled;
      setState(() => _isMicOn = audioTrack.enabled);
    }
  }

  void _connectToAssistant() {
    setState(() => _isConnecting = true);
    
    // Simulate connection process
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _isConnecting = false;
        _isConnected = true;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connected to AI Medical Assistant'),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  void _disconnectFromAssistant() {
    setState(() {
      _isConnected = false;
      _isConnecting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Video Assistance - ${widget.emergencyType.toUpperCase()}'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isCameraOn ? Icons.videocam : Icons.videocam_off),
            onPressed: _toggleCamera,
          ),
          IconButton(
            icon: Icon(_isMicOn ? Icons.mic : Icons.mic_off),
            onPressed: _toggleMicrophone,
          ),
        ],
      ),
      body: Column(
        children: [
          // Video Area
          Expanded(
            child: Stack(
              children: [
                // Remote video (AI Assistant)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.grey.shade900,
                  child: _isConnected
                      ? RTCVideoView(_remoteRenderer)
                      : _buildPlaceholderVideo(),
                ),
                
                // Local video (User camera)
                Positioned(
                  top: 20,
                  right: 20,
                  child: Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _isCameraOn
                          ? RTCVideoView(_localRenderer, mirror: true)
                          : Container(
                              color: Colors.black,
                              child: const Center(
                                child: Icon(
                                  Icons.videocam_off,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),

                // Connection Status
                Positioned(
                  top: 20,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isConnected
                          ? Colors.green
                          : _isConnecting
                              ? Colors.orange
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isConnected
                              ? 'LIVE'
                              : _isConnecting
                                  ? 'CONNECTING'
                                  : 'DISCONNECTED',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Control Panel
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Emergency Info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.emergency, color: Colors.red.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Emergency Type: ${widget.emergencyType.toUpperCase()}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'AI Medical Assistant will provide real-time guidance based on your emergency type.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Control Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildControlButton(
                        icon: _isCameraOn ? Icons.videocam : Icons.videocam_off,
                        label: 'Camera',
                        isActive: _isCameraOn,
                        onPressed: _toggleCamera,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildControlButton(
                        icon: _isMicOn ? Icons.mic : Icons.mic_off,
                        label: 'Microphone',
                        isActive: _isMicOn,
                        onPressed: _toggleMicrophone,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Connection Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isConnecting
                        ? null
                        : _isConnected
                            ? _disconnectFromAssistant
                            : _connectToAssistant,
                    icon: _isConnecting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Icon(_isConnected ? Icons.call_end : Icons.video_call),
                    label: Text(
                      _isConnecting
                          ? 'CONNECTING...'
                          : _isConnected
                              ? 'END CALL'
                              : 'CONNECT TO AI ASSISTANT',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isConnected ? Colors.red : const Color(0xFF1aa3a3),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderVideo() {
    return Container(
      color: Colors.grey.shade900,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.smart_toy,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'AI Medical Assistant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isConnecting
                  ? 'Connecting...'
                  : 'Tap "Connect" to start video assistance',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF1aa3a3) : Colors.grey.shade300,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(
                icon,
                color: isActive ? const Color(0xFF1aa3a3) : Colors.grey,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? const Color(0xFF1aa3a3) : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}