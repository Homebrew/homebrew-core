class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.17.7/gopass-1.17.7.tar.gz"
  sha256 "26212e0ec1fe05c7b62bd01a7cce4a5e7ab130b19eef16645cc1f4144cb39d27"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "a28635818e43bebd2e79c3e57fd5934951801ccccaa29688c549ffaca8c060f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64a75d4f4139c8ee9180f201ffe9ccd9ae3ceb7376b29f2668249a90e1da07eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50701266bc6732a7558c423bd0f84588d83127623ebdc0842db17ec53a191ca9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "37d29619a9b20a6d062bb3cf9466476a44b618075eccdf73045927b2bd384a0d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "732c218be239c481570c6c2683f153b9de3a83b65c157d96e595970a52d35352"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "becf35f5a3f53e2c6782bbdf3dabe2ed08c1e754dc5bc01049cd4201a5e73f69"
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
