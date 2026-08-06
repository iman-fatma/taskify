/// Simple data model for onboarding content.
/// Trick: keeping content (text/images) separate from UI means later,
/// if you fetch these from Firebase Remote Config or a CMS, you only
/// change this file — not the screen.
class OnboardingModel {
  final String image;
  final String title;

  const OnboardingModel({
    required this.image,
    required this.title,
  });
}

final List<OnboardingModel> onboardingData = [
  const OnboardingModel(
    image: 'assets/images/onboarding1.png',
    title: 'Order from your favourite\nstores or vendors',
  ),
  const OnboardingModel(
    image: 'assets/images/img.png',
    title: 'Choose from a wide range of\ndelicious meals',
  ),
  const OnboardingModel(
    image: 'assets/images/onboarding3.png',
    title: 'Enjoy instant delivery\nand payment',
  ),
];
