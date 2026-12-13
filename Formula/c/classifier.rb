class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.2.1.tar.gz"
  sha256 "dd4e579a5a1e74ae2f5e6d802b7ab907795e8de539a38974aac3f98f859bf2a1"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "07a4aaf6a19472639850ee8252337e653ff30be587a90c3022eb7c57f2e23311"
    sha256 cellar: :any, arm64_golden_gate: "9fddb9115b40120da7d8898513394364af241da44a4c198f844d03736bade3a9"
    sha256 cellar: :any, arm64_tahoe:       "d67031b8f248c0e1f82d7167dec22e40f19f662317cb7a1d1c37f3249860deee"
    sha256 cellar: :any, arm64_sequoia:     "eb9ee048e6c57395119c521dd03f4957782245143a146479ab42362d02b48737"
    sha256 cellar: :any, arm64_linux:       "dcbb164d546a3a62933579eacf38ade199c1c7c8bd236097123e566c48da6102"
    sha256 cellar: :any, x86_64_linux:      "c1c260ddde813642ff23be8df87f864f40e88db4536ac47c0e21e238b6b100c0"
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
