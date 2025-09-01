import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../controllers/news_controller.dart';

class DetailPage extends StatelessWidget {
  final Article article;
  final NewsController controller = Get.find<NewsController>();

  DetailPage({required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitle(),
                      const SizedBox(height: 12),
                      _buildMetaInfo(),
                      const SizedBox(height: 16),
                      const Divider(height: 1, thickness: 1),
                      const SizedBox(height: 16),
                      _buildDescription(),
                      const SizedBox(height: 16),
                      if (article.content.isNotEmpty &&
                          article.content != article.description)
                        _buildContent(),
                      const SizedBox(height: 16),
                      _buildReadMoreButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250.0,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      actions: [
        Obx(
          () => IconButton(
            icon: Icon(
              controller.isFavorite(article)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: controller.isFavorite(article) ? Colors.redAccent : Colors.white,
            ),
            onPressed: () => controller.toggleFavorite(article),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: () => _shareArticle(),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: article.url,
          child: Container(
            decoration: BoxDecoration(
              image: article.urlToImage.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(article.urlToImage),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.4),
                        BlendMode.darken,
                      ),
                    )
                  : null,
            ),
            child: article.urlToImage.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 80,
                      color: Colors.white54,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      article.title,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        height: 1.3,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildMetaInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.source, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                article.source,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              _formatDate(article.publishedAt),
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        if (article.author.isNotEmpty && article.author != 'Unknown Author')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Oleh: ${article.author}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      article.description,
      style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Konten:',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          article.content,
          style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildReadMoreButton() {
    return Container(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _launchURL(article.url),
        icon: const Icon(Icons.open_in_new),
        label: const Text('Baca Selengkapnya'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.blueAccent,
          side: const BorderSide(color: Colors.blueAccent, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _launchURL(String url) async {
    if (url.isNotEmpty) {
      final Uri uri = Uri.parse(url);
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        Get.snackbar(
          'Error',
          'Tidak dapat membuka link: $e',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void _shareArticle() {
    // Uses the share_plus package
    Share.share(
      '${article.title}\n\nBaca selengkapnya di: ${article.url}',
      subject: article.title,
    );
  }
}

class Share {
  static void share(String s, {required String subject}) {}
}
