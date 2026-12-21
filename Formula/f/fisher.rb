class Fisher < Formula
  desc "Plugin manager for the Fish shell"
  homepage "https://github.com/jorgebucaran/fisher"
  url "https://github.com/jorgebucaran/fisher/archive/refs/tags/5.0.0.tar.gz"
  sha256 "a58f93c34629bc0e456be5ca2fad6d059dbe3ff1d9035536325e827945f8a968"
  license "MIT"

  bottle do
    manifest_sha256 "3b8a6f19e806a0bb1d5372a08f16a59d373e2e2794b6be5dcc18aa9ca25abb14"
    sha256 cellar: :any_skip_relocation, all: "cae7958ea3ce693fed6fcd26a450cac07585bd5966624d8d5242d83750e1aa87"
  end

  depends_on "fish"

  allow_network_access! :test

  def install
    fish_function.install "functions/fisher.fish"
    fish_completion.install "completions/fisher.fish"
  end

  test do
    system formula_opt_bin("fish")/"fish", "-c", "fisher install jethrokuan/z"
    assert_equal File.read(testpath/".config/fish/fish_plugins"), "jethrokuan/z\n"
  end
end
