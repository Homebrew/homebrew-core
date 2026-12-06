class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.17.6/gopass-1.17.6.tar.gz"
  sha256 "78cf9ccfadfa220a7526fe1c2ea0504e186ab9337c5ca7d3a9da1d0765daa6a1"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "716f56f3b17688b919226d031ee1cc900f407fa87408adec0bed7423961ece9c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f4732abb71c23fdb0df351a58ed00c5135f9fb4b5dd703ac26a018550195086"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98774e1947ebf780ce7bcee361c2ff6cbb51ef9ecdd4dde986452b277b5a783c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4dcae370e827394ab222f2dcd28077a297a474c940f95ce47c5c36c09f5d1918"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4a9ed15e6c25eceafc1b74d4f6f1d0464e077967db1145679536aebf01e9091e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36df044182efaddeedd5d00a222af4aefd08f6d4616f097faff094b05a4a99f1"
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
