class Fisher < Formula
  desc "Plugin manager for the Fish shell"
  homepage "https://github.com/jorgebucaran/fisher"
  url "https://github.com/jorgebucaran/fisher/archive/refs/tags/5.0.0.tar.gz"
  sha256 "a58f93c34629bc0e456be5ca2fad6d059dbe3ff1d9035536325e827945f8a968"
  license "MIT"

  bottle do
    manifest_sha256 "e47ddbaad7e76eddd203ae5a7bd617a7c92d2c8993b2841bece3103242532e32"
    sha256 cellar: :any_skip_relocation, all: "87b3e119018e5b07504fd5c9a2dcae8cc52f9c6c7856e2dd00fcce95f877f559"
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
