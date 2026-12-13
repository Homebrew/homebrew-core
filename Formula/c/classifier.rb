class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "e44ce07e8e7720ec12b4c79c2d632e42ee379024138680e26436d3cb7dfc92b2"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "019a71d06fef93e3824e29dccac626a34db4ea511260f93c1d3209e86c8ffb05"
    sha256 cellar: :any, arm64_golden_gate: "f8b28f3a2124d89e0a2587717a4ec051ba1044fbe3f7e2ebb38574dbbb5540ba"
    sha256 cellar: :any, arm64_tahoe:       "8932157971d3c179f37a1a54496f6f58ee9c674f9fbaff3b7415cded28faed63"
    sha256 cellar: :any, arm64_sequoia:     "b4be8c0bc6171b29c58289b8e626c9e99e38952b5abef0f59f8c064d41c47ac5"
    sha256 cellar: :any, arm64_linux:       "69b0e150927ce3aa4e10bdcc402cb6625f932edf825f33373e0539ee007f4bd3"
    sha256 cellar: :any, x86_64_linux:      "4ae19dc9de7d186794ff591069d7442b49cdfa5ba8427fd9868e6349e4b7b9f2"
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
