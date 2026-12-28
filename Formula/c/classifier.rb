class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "6ec68841e4c45a3d275c76c292e70ee5bd279b649a44642a0f1de547123e58ee"
  license "LGPL-2.1-or-later"
  revision 1

  bottle do
    manifest_sha256 "2a829b21d6f0cab02ed65da1b8c0677675ccbe6ca92d1725091534378894c9fc"
    sha256 cellar: :any, arm64_golden_gate: "386fcfaa3bd47a8d6da3d461154dbc066fa1759fa8a6adef188220e586327743"
    sha256 cellar: :any, arm64_tahoe:       "56b0a60aece82009200f48cec6e91f32d17bfd89038d9d2d2945ef215e28a11a"
    sha256 cellar: :any, arm64_sequoia:     "4365b7604c1745afa286b2dcfcfcebaa4e85a2d7dd5dc812e27abf39e1231e13"
    sha256 cellar: :any, arm64_linux:       "526c152a6159c1ff0a64407b89a8080b6f61c9049f804e459ac3e56c18da01f3"
    sha256 cellar: :any, x86_64_linux:      "9e4224ff9ecda99d2faa743ad033565ef049e8286d8520111512cbc5a89a0aa5"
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
