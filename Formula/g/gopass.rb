class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.18.2/gopass-1.18.2.tar.gz"
  sha256 "9e1d66507bc9c70b5046f057f27e8a42b7e236b337f4e8bf4f95983700eebf9f"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "b13c26a7ec30dea988e5d15289c8e6df9be5c46ba372891d9f5012b87ab474eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6b02d15bed3972e8041103380c9f4dba9b2b3b2ec5b8854517165ac353b3094"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe6eef7028fd9e0ab4d83f61cfc40967756cd280dc185dc4d97f89524a14ee93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1135a68a00e55aff67e0114143412f1946043d61e78ddeb977f4d12bfa08e59"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1aa736eeefcd9f88bfbab46b6eb43f17ad8af95f5f36e7cc6baf9fc5d926cf24"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "24fd0f81382a89cddd9f8a534a1a90aafeff343f81470f8ccc6e0443ecbf7215"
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
