class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "6ec68841e4c45a3d275c76c292e70ee5bd279b649a44642a0f1de547123e58ee"
  license "LGPL-2.1-or-later"
  revision 1

  bottle do
    manifest_sha256 "2408a032cd8a031173cb135e3214419bb013dded812d8a425c06ee2d6b6af3b6"
    sha256 cellar: :any, arm64_golden_gate: "fd3467637c07524e4b7f4d23471e22fab339aae579b1795220f1c31eb999a313"
    sha256 cellar: :any, arm64_tahoe:       "4c7522b8f566d99dce05eda5ac22a37ea8f4267e182ef303ac8fb1c5bab0d6da"
    sha256 cellar: :any, arm64_sequoia:     "2cc96b624c49812578eaf92948d6b8393714028bbedba6fc4aadc2d48b7c9472"
    sha256 cellar: :any, arm64_linux:       "b0c37606dbebe666e1467938a4addc4a15b70de318e97d03a0b0b53d92c44f5c"
    sha256 cellar: :any, x86_64_linux:      "0fd0d3e9793fbaac2bcf7ed2d793825af61846ddf0e125af33229a308587c45c"
  end

  depends_on "ruby"

  allow_network_access! :test

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/classifier"
    bin.install libexec/"bin/keywords"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/classifier --version")

    # Test with pre-trained remote model (SMS spam detection)
    output = shell_output("#{bin}/classifier -r sms-spam-filter 'You won a free iPhone'")
    assert_match "spam", output.downcase

    output = shell_output("#{bin}/classifier -r sms-spam-filter 'Meeting at 3pm tomorrow'")
    assert_match "ham", output.downcase

    assert_match version.to_s, shell_output("#{bin}/keywords --version")

    # keywords ships no pre-trained model, so fit a vocabulary first
    (testpath/"corpus.txt").write <<~TEXT
      Ruby is an elegant programming language
      Python is a popular programming language
      Machine learning uses neural networks
    TEXT
    system bin/"keywords", "fit", "-m", testpath/"model.json", testpath/"corpus.txt"
    assert_path_exists testpath/"model.json"

    output = shell_output("#{bin}/keywords -m #{testpath}/model.json 'elegant ruby'")
    assert_match "elegant", output
  end
end
