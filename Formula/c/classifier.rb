class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "a39d781936aad7ff6d1a7424f27c69c872aa3524ac5416080a40fc2b187eb23c"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "548a9c5fe4bc5f3a48c9db0d58d5153f09535c5cf16009dd50b867d14530a396"
    sha256 cellar: :any, arm64_golden_gate: "361b9e477c62767df1b3505066f37eb901743cfb9b2ff193d07db13c0d2c1368"
    sha256 cellar: :any, arm64_tahoe:       "11630e698bd88e2faabfbbcc0de8268f071a8bb0c2235124a885f37fbeeec048"
    sha256 cellar: :any, arm64_sequoia:     "c33f8660d056601041374a9c1a0b9cb5d94ef9fb13ace9e96e54ffc967cb26c6"
    sha256 cellar: :any, arm64_linux:       "85355ccf74d04d9531297ddc3e9cfd28c7d80af04134420f0e5012cb026062ad"
    sha256 cellar: :any, x86_64_linux:      "1f3587a2af57da5b9d7ca9fbf5316931a2d3f6b5239316a42e98e38df1c15b8d"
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
