class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.18.3/gopass-1.18.3.tar.gz"
  sha256 "9871df441f9728d4184b69b0b971f2ac39c2f9f7c88b70f55693c12b4459d0a5"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "07b2a41fc8049e4cad33deafb3b776e6e8460d33c17c16557c9db6599a635f3d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f0f145f1e3e741c578bdb4ca4fc35168765340a3f01c88b26b728e9cbf98a07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fa3af1375d7f381efcac2d651bfab62472f6de7fe98aad8f38885f965ad9ffc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8969cfe413ee0b1541390eb14125ba457cf6a039036200a40ad7f4512b10a0cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "547520961afa8a9a863916a66d91a1893b88e8f3ad11140bfd41a419c03d745c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1de780f2d3d494a07d9c52a3328c987015d2980bc4a8976f60f06e2fdcaedd98"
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
