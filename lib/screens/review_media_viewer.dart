import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import '../config/api_config.dart';

class ReviewMediaViewer extends StatefulWidget {
  final List<String> mediaUrls;
  final List<String> mediaTypes; // 'image' or 'video'
  final int initialIndex;

  const ReviewMediaViewer({
    Key? key,
    required this.mediaUrls,
    required this.mediaTypes,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<ReviewMediaViewer> createState() => _ReviewMediaViewerState();
}

class _ReviewMediaViewerState extends State<ReviewMediaViewer> {
  late PageController _pageController;
  late int _currentIndex;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _initializeVideoIfNeeded(_currentIndex);
  }

  void _initializeVideoIfNeeded(int index) {
    _videoController?.dispose();
    _videoController = null;

    if (widget.mediaTypes[index] == 'video') {
      _videoController = VideoPlayerController.networkUrl(
          Uri.parse(ApiConfig.fixImageUrl(widget.mediaUrls[index])))
        ..initialize().then((_) {
          if (mounted) setState(() {});
          _videoController!.play();
        });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: Text('${_currentIndex + 1}/${widget.mediaUrls.length}',
            style: const TextStyle(color: Colors.white)),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.mediaUrls.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
          _initializeVideoIfNeeded(index);
        },
        itemBuilder: (context, index) {
          final url = widget.mediaUrls[index];
          final type = widget.mediaTypes[index];

          if (type == 'video') {
            return Center(
              child: _videoController != null &&
                      _videoController!.value.isInitialized
                  ? AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          VideoPlayer(_videoController!),
                          VideoProgressIndicator(_videoController!,
                              allowScrubbing: true),
                          FloatingActionButton(
                            mini: true,
                            backgroundColor: Colors.black54,
                            child: Icon(
                              _videoController!.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                _videoController!.value.isPlaying
                                    ? _videoController!.pause()
                                    : _videoController!.play();
                              });
                            },
                          ),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(),
            );
          } else {
            return Center(
              child: InteractiveViewer(
                minScale: 0.1,
                maxScale: 5.0,
                boundaryMargin: const EdgeInsets.all(double.infinity),
                panEnabled: true,
                scaleEnabled: true,
                child: CachedNetworkImage(
                  imageUrl: ApiConfig.fixImageUrl(url),
                  fit: BoxFit.contain,
                  placeholder: (context, url) =>
                      const CircularProgressIndicator(),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.error, color: Colors.white),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
