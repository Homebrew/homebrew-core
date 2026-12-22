class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.18.1/gopass-1.18.1.tar.gz"
  sha256 "811024757838224b356a4c395a25efd5c2098c4c508f65543f3e6878f5072413"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "cc07834feb2f9982ff503c930cc41876eb5439e8f02ca7a7aca93bd6d6f70eda"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d559d2eeb8c8b2926597caa73aa2c0a4d8ece938dab82ef74d32f2a8ae15eb7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ff8ab419baf871d438395beef75c7381b8bac10e6927aec78c680bb7563ecd6f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3634f3376b29e2bf27722bdb8613ba9fa33e0f9c86303fe8ec4504f59ace045e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc70e2c5762b9f9fbb681a0016a7a23b657f8539d83f43b25d2e0a7dae792ce4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a9e8021a0c4b2c142495a874d5d3c58e1f52613469e0f02f8111509c5509c292"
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
