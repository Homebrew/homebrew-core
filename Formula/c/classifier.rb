class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v2.7.2.tar.gz"
  sha256 "9fb8bbb406b8a6eb37788d40341ddea2170326d7cf7cc94c9fdcd0d05513e053"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "e1b264817ed2a2be35f5fdefd67ff82698c904664a7df19c0611db043d7d2fc5"
    sha256 cellar: :any, arm64_golden_gate: "6029320ecdb03f4d2c6b83e3e512a485ac443e274b44054f84a3c6d70835821c"
    sha256 cellar: :any, arm64_tahoe:       "67a53ab901158d1c9bb97ee2632ac764ca90e3e708139a4167b79c31d27622f6"
    sha256 cellar: :any, arm64_sequoia:     "19420b0416fa22b4b26a8e7000a8d55dd4671aef11f06053f4d0711ecedd8062"
    sha256 cellar: :any, arm64_linux:       "26051f8bd0e4fcc57b64a7d8651e8fbde07b1e38d76157431628ea61c43c8fb8"
    sha256 cellar: :any, x86_64_linux:      "cbcd703e5f3586d63ae70da5e3832c939e458566ecb1bfd4ef0df7cf3c1f1b34"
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
