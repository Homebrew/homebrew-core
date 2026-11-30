class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v2.7.2.tar.gz"
  sha256 "9fb8bbb406b8a6eb37788d40341ddea2170326d7cf7cc94c9fdcd0d05513e053"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "72e7831f52d7b6c4543765c9293fb24e3ab4406f1c741532f14a16dfb6093441"
    sha256 cellar: :any, arm64_golden_gate: "705ee125113eaed489be4b096e93c4f090da04020d255acf153d49979a899bc0"
    sha256 cellar: :any, arm64_tahoe:       "9976ae524a3cd32f86011fee5cc1b4e3a53191711112ecf92116cccf6cf875fb"
    sha256 cellar: :any, arm64_sequoia:     "4a97b62fcfdeab242e000d3c09271296281d99711e890af7b888ef6cc8542552"
    sha256 cellar: :any, arm64_linux:       "c5376df47a60052595c2f26d39854955efa88a7b189b18cdbb2c6111964c63da"
    sha256 cellar: :any, x86_64_linux:      "42f54c47f88cbc4b7be40fe9c89c382b61de6cbb399523f9b00dd710e5ffb21b"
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
