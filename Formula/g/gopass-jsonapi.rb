class GopassJsonapi < Formula
  desc "Gopass Browser Bindings"
  homepage "https://github.com/gopasspw/gopass-jsonapi"
  url "https://github.com/gopasspw/gopass-jsonapi/archive/refs/tags/v1.17.8.tar.gz"
  sha256 "07804549524d0fc19cd9bb705733494048d6af85514bfba83bdf456ad49daacb"
  license "MIT"
  head "https://github.com/gopasspw/gopass-jsonapi.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e202dc44db72183e233eebeb828723c1562ade5c7b38ee7827dc77acbc0dbc71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b478f76d71b6835126808fb3004d0f413edd21b60c523b3f717b632f9487081"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0267b7e2814223935dc7e51b3040ac2aad096c2db29db69b3a170bcb7439937f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "65e4bf8bc8f678fce75f14ff7c34b679e8cad61c68bd5f4ecae92899f77f2345"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f3e1eb65effb8655f01ef194ddd958f8f2a8bbc86dc2cf2e01d0abc0d664e968"
    sha256 cellar: :any,                 x86_64_linux:      "b63f8b4ad417c8986b80b09850f531247b383a7d41fd268f6006e39a0be0fd75"
  end

  depends_on "go" => :build
  depends_on "gopass"

  on_macos do
    depends_on macos: :sonoma # for SCScreenshotManager
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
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

      system formula_opt_bin("gopass")/"gopass", "init", "--path", testpath, "noop", "testing@foo.bar"
      system formula_opt_bin("gopass")/"gopass", "generate", "Email/other@foo.bar", "15"
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
      system formula_opt_bin("gnupg")/"gpgconf", "--homedir", "keyrings/live",
                                                 "--kill", "gpg-agent"
    end

    assert_match(/^gopass-jsonapi version #{version}$/, shell_output("#{bin}/gopass-jsonapi --version"))

    msg = '{"type": "query", "query": "foo.bar"}'
    assert_match "Email/other@foo.bar",
      pipe_output("#{bin}/gopass-jsonapi listen", "#{[msg.length].pack("L<")}#{msg}")
  end
end
