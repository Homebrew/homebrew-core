class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.4.3.tar.gz"
  sha256 "08014d6ca4356e374f5c6fe5bd5a0739910defefcb187036ff416796c7f2def3"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "596f1ad31a49a58dc6489c8628d85b8ce157e63c96c488257c92c70d819027e9"
    sha256 cellar: :any, arm64_golden_gate: "9931188ea52410c1e4a1e437fe13fa2a81c1e06dee8b4a9b12ebac01ce901166"
    sha256 cellar: :any, arm64_tahoe:       "9553e9b4e6051788bd9cb55de0733b2a6e72dabe0a2d6f27198e6e88f88693ad"
    sha256 cellar: :any, arm64_sequoia:     "6f489902ee5e18aab7a0009a34786a29e8605a75f48c4e8531e9a76bcd5e9392"
    sha256 cellar: :any, arm64_linux:       "3903a526ccbf32e3939d34231ca0ed720f544897231e05dc5cec498176694e19"
    sha256 cellar: :any, x86_64_linux:      "b098eabdade44eb223ab8a75b8dbf64a47de29bf63969c774062e3cbbc7157ba"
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
