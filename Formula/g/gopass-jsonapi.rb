class GopassJsonapi < Formula
  desc "Gopass Browser Bindings"
  homepage "https://github.com/gopasspw/gopass-jsonapi"
  url "https://github.com/gopasspw/gopass-jsonapi/archive/refs/tags/v1.17.6.tar.gz"
  sha256 "b699f9c2f6dc2f65f0eb9423928c9199a3bb383f353937bbc75d23edb4aa474c"
  license "MIT"
  head "https://github.com/gopasspw/gopass-jsonapi.git", branch: "master"

  bottle do
    manifest_sha256 "ad46fa6f0feb51e95b0e75890a8b1121de719ffb314cbbfec892dbdbd4f3aac2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c20f9f920ed95630716688db5c16480c3542dad0ef95b7b1848303734b622a09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44d8ae76635e3be6844e39c9001e06bc7729649244a43d6e8fd9c543e45b2827"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a6135d74e93a421b26af206a3615a9f97224c11bf911bef8fe8cabe512b0afc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f390161e9d5da2d20bae22c29d62e0d54d9063bc79ad202fbe8d988d6d2ef06e"
    sha256 cellar: :any,                 x86_64_linux:      "7920ef9446ec70c991196306423b4206a4e00162bdd514490ca594b3279f80f8"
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
