class Ddgr < Formula
  include Language::Python::Shebang

  desc "DuckDuckGo from the terminal"
  homepage "https://github.com/jarun/ddgr"
  url "https://github.com/jarun/ddgr/archive/refs/tags/v2.3.tar.gz"
  sha256 "d3c51d5e0e6a793b0c926647af2c3026dede57cf871a43dc03d495242f7edf69"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "9fb38c52c4f69c2b336ca0e152e1e8486dc3969d632f49b31d7bde84840dc687"
    sha256 cellar: :any_skip_relocation, all: "89be3ebf820055011f1d583c551b69bc95710c86154204d3862f076a4f1bc51b"
  end

  uses_from_macos "python"

  deny_network_access!

  def install
    rewrite_shebang detected_python_shebang(use_python_from_path: true), "ddgr"
    system "make", "install", "PREFIX=#{prefix}"
    bash_completion.install "auto-completion/bash/ddgr-completion.bash" => "ddgr"
    fish_completion.install "auto-completion/fish/ddgr.fish"
    zsh_completion.install "auto-completion/zsh/_ddgr"
  end

  test do
    ENV["PYTHONIOENCODING"] = "utf-8"
    assert_match "q:Homebrew", shell_output("#{bin}/ddgr --debug --noprompt Homebrew 2>&1", 1)
  end
end
