class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.17.8/gopass-1.17.8.tar.gz"
  sha256 "55ec40b422c4c1babdc3330e061c47e2ba92ab6a79315ed9b0b5ecb375b63b11"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "2f2ca61a70f857ed96aeaaaa6ca4501f20d58a1b40d11924adbf095feccfdb25"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca8bb2b3f0bc79b5e70c8da521cca780fe3831e1d1da2c0440f220222626d20c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f63c488e28819593c0df2bc99ce8f3dedaeaa5303698be02292cfb9ff17e3e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0e4d578aabdc4cb26f702cc71b4a262a4aeecc3522f0f1737c74eb2dfe8d405"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7f6711c84da69fac9e74a4a610ba412ac82261b4db4f51718c916774f8f4ed1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "29380150c37eadf3654f372b95679c1a9743e14148020cf2a004647eefe500b2"
  end

  depends_on "go" => :build
  depends_on "gnupg"

  on_macos do
    depends_on "terminal-notifier"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    args = ["PREFIX=#{prefix}/"]
    # Build without -buildmode=pie to avoid patchelf.rb corrupting binary
    args << "BUILDFLAGS=$(BUILDFLAGS_NOPIE)" if OS.linux?

    system "make", "install", *args

    bash_completion.install "bash.completion" => "gopass"
    fish_completion.install "fish.completion" => "gopass.fish"
    zsh_completion.install "zsh.completion" => "_gopass"
    man1.install "gopass.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gopass version")

    (testpath/"batch.gpg").write <<~GPG
      Key-Type: RSA
      Key-Length: 2048
      Subkey-Type: RSA
      Subkey-Length: 2048
      Name-Real: Testing
      Name-Email: testing@foo.bar
      Expire-Date: 1d
      %no-protection
      %commit
    GPG
    begin
      system formula_opt_bin("gnupg")/"gpg", "--batch", "--gen-key", "batch.gpg"

      system bin/"gopass", "init", "--path", testpath, "noop", "testing@foo.bar"
      system bin/"gopass", "generate", "Email/other@foo.bar", "15"
      assert_path_exists testpath/"Email/other@foo.bar.gpg"
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
      system formula_opt_bin("gnupg")/"gpgconf", "--homedir", "keyrings/live",
                                                 "--kill", "gpg-agent"
    end
  end
end
