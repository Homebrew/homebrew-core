class Gopass < Formula
  desc "Slightly more awesome Standard Unix Password Manager for Teams"
  homepage "https://www.gopass.pw/"
  url "https://github.com/gopasspw/gopass/releases/download/v1.18.0/gopass-1.18.0.tar.gz"
  sha256 "3b483ea464fc3796a886b279af329044684040252e907360dcb0b3eca9cdb4a6"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gopasspw/gopass.git", branch: "master"

  bottle do
    manifest_sha256 "606521410874b7a0adef5c1c519978715fa59b827079c42df795c072164e732e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5a476b37e8afe1c5a8393f1020776fec15675d406d9f52bbf6b644e6a0b693d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fafb74992021ae5958833c9494f647fdb4c51e8bb6ad10f5db2b798b8c62626d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9553b81f52ec95e4e6bd3966e16cc3686bf003e3f959b26a81ef1590ad1b64bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1bef2cf5571e504ed53ea89cdac066fbf48e6cca36762ff192d24bcdae508759"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "63f82d500149ef19b96c7ada395317a2e06737ebc0a0dcd0a2f106ca21e6c3ff"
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
