class GitSecret < Formula
  desc "Bash-tool to store the private data inside a git repo"
  homepage "https://sobolevn.me/git-secret"
  url "https://github.com/sobolevn/git-secret/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "1cba04a59c8109389079b479c1bf5719b595e799680e10d35ce9aa091cb752af"
  license "MIT"
  head "https://github.com/sobolevn/git-secret.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "7c99287d9d1a739a02364145cb0e93f234dba627c63bfc566fc5079ebae5ee13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e2d24b583e9e65b2ba4645b6aab47c8130dad681ed4dc816960239cf289ad40e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2d24b583e9e65b2ba4645b6aab47c8130dad681ed4dc816960239cf289ad40e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2d24b583e9e65b2ba4645b6aab47c8130dad681ed4dc816960239cf289ad40e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ae5f6e5549712ce0d7155cd1fc6627c1bc61038ffefe7804a2c19c191bfac8b2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ae5f6e5549712ce0d7155cd1fc6627c1bc61038ffefe7804a2c19c191bfac8b2"
  end

  depends_on "gawk"
  depends_on "gnupg"

  deny_network_access!

  def install
    # Keep the shell glob order consistent when concatenating scripts for an :all bottle.
    ENV["LC_ALL"] = "C"
    system "make", "build"
    system "bash", "utils/install.sh", prefix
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
      system "git", "init"
      system "git", "config", "user.email", "testing@foo.bar"
      system "git", "secret", "init"
      assert_match "testing@foo.bar added", shell_output("git secret tell -m")
      (testpath/"shh.txt").write "Top Secret"
      (testpath/".gitignore").append_lines "shh.txt"
      system "git", "secret", "add", "shh.txt"
      system "git", "secret", "hide"
      assert_path_exists testpath/"shh.txt.secret"
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
    end
  end
end
