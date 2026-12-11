class Zoxide < Formula
  desc "Shell extension to navigate your filesystem faster"
  homepage "https://github.com/ajeetdsouza/zoxide"
  url "https://github.com/ajeetdsouza/zoxide/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "86f29b85c02341f05d41407357bb061934ad0e9cb4c620cb14be39bf45a36508"
  license "MIT"

  bottle do
    manifest_sha256 "3c7fac0fb3c95c36397e64878ab7ee9a3ebaae6247b9be716a0611b848b1f0cf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7015dac31d6f50c588bb2faccef09aaf9e535514aec5e66df4ed924c35c6d4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cf03ddd9921e1d0d0b958b49340b1e0e769f353d2fa073c6ed0fd504b7580aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b748347b19fb400e69717371344091bfc5045a8875135b138c2c4d01230ebc0f"
    sha256 cellar: :any,                 arm64_linux:       "84958f86ac703d04d0a2eb109f3ba1a02e6caf5ee501d209a4eaf055b06f1207"
    sha256 cellar: :any,                 x86_64_linux:      "e1752a343c80ad12ec435a7275bd97cb689f65ca96d4e1f540533f0d1f46a75a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    bash_completion.install "contrib/completions/zoxide.bash" => "zoxide"
    zsh_completion.install "contrib/completions/_zoxide"
    fish_completion.install "contrib/completions/zoxide.fish"
    share.install "man"
  end

  test do
    assert_empty shell_output("#{bin}/zoxide add /").strip
    assert_equal "/", shell_output("#{bin}/zoxide query").strip
  end
end
