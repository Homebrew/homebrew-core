class Toast < Formula
  desc "Tool for running tasks in containers"
  homepage "https://github.com/stepchowfun/toast"
  url "https://github.com/stepchowfun/toast/archive/refs/tags/v0.48.2.tar.gz"
  sha256 "45fadfadfc7ec64223dfa5a15878a0969ab6d9488471ed0f5b2017ac10d89165"
  license "MIT"
  head "https://github.com/stepchowfun/toast.git", branch: "main"

  bottle do
    manifest_sha256 "d8f5d16aedc1a866fda4abf2ca95346c4b8d673b419870f5b7c4290c1206af56"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9d9a80ef79b67a39e578dd06d110775c66ad7035ecb924868f6583bdcd03095"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "923d7886875acdd3156fe7f66ce07a2426f4227fdf016f57ec374fce739ab080"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b59c199708d20c306e473d2918736b2e12fec84fd72b9c540c3ef33365c1bc8"
    sha256 cellar: :any,                 arm64_linux:       "2c61520279798d678a8bf52af9da792294901665594586d637f1da5d72492b9b"
    sha256 cellar: :any,                 x86_64_linux:      "01499fa440ceabdc0b6b032e9c93ebe591cffdcbd4982425052fbeb1c1a66892"
  end

  depends_on "rust" => :build

  conflicts_with "libgsm", because: "both install `toast` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "man/toast.1"
  end

  test do
    (testpath/"toast.yml").write <<~YAML
      image: alpine
      tasks:
        homebrew_test:
          description: brewtest
          command: echo hello
    YAML

    assert_match "homebrew_test", shell_output("#{bin}/toast --list")
  end
end
