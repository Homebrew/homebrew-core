class Classifier < Formula
  desc "Text classification with Bayes, LSI, kNN, Logistic Regression, and TF-IDF"
  homepage "https://rubyclassifier.com"
  url "https://github.com/cardmagic/classifier/archive/refs/tags/v3.4.3.tar.gz"
  sha256 "08014d6ca4356e374f5c6fe5bd5a0739910defefcb187036ff416796c7f2def3"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "4078a6e8ccac2d4d6be2da1aa0967eb013736f7cc9a602a10474c62f9cd1a9dc"
    sha256 cellar: :any, arm64_golden_gate: "05325890557fbd05d3c78cb70bfce5360348397626d57e5ff7b1f2a8f2f30401"
    sha256 cellar: :any, arm64_tahoe:       "203b172d81b0a71f45b85381ec0a5dba4e5ed2829e4a23bc069ee0f5aa01c15d"
    sha256 cellar: :any, arm64_sequoia:     "c00f7135376e4af1884d8905a3b56a51128eeedbdf365d9ee57ff5804644db54"
    sha256 cellar: :any, arm64_linux:       "ffcc1da5d0ff9c67485e55d05e1d199bbe3a36489dc299a3184e87caaa806cdd"
    sha256 cellar: :any, x86_64_linux:      "b77529bc9d697a2fdac45fcbbf50d47226f994b5b9d1697bb7afb81900924ef1"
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
