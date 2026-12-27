class GitCredentialLibsecret < Formula
  desc "Git helper for accessing credentials via libsecret"
  homepage "https://git-scm.com"
  url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.98.0.tar.xz"
  sha256 "e47d8a27b093a7f1c3bb7dd0b11af9a9f187b14b62349033f45e7e3c7ad15725"
  license "GPL-2.0-or-later"
  head "https://github.com/git/git.git", branch: "master"

  livecheck do
    formula "git"
  end

  bottle do
    manifest_sha256 "99ce3d1cb3b24558e845508bdf1b6e3c54c565e6645b4d1411c3ba9d992af7c9"
    sha256 cellar: :any, arm64_golden_gate: "9a39eb19a4836bc84d7502fa905bee2b5d1aecf5f22610963148b4b539a4b888"
    sha256 cellar: :any, arm64_tahoe:       "dba20d14e83c35ab967f0e54cc1d578f2fb678c64db1b8d186caa98196a543b1"
    sha256 cellar: :any, arm64_sequoia:     "655cb6d72fcaaadabe999e74ff2740e3075e26121b86355428662e2b3d04b37c"
    sha256 cellar: :any, arm64_linux:       "29a184d86efa1a41d37b0b262d6d0c02a453ce229d04bdc27ecbdd41d86ea3b6"
    sha256 cellar: :any, x86_64_linux:      "c5d47ec8e9bfb4fb4424659393e6a42abe89bf83bb1c36f9ad4a5567ede36aa8"
  end

  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "libsecret"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    cd "contrib/credential/libsecret" do
      system "make"
      bin.install "git-credential-libsecret"
    end
  end

  test do
    input = <<~EOS
      protocol=https
      username=Homebrew
      password=123
    EOS

    output = <<~EOS
      username=Homebrew
      password=123
    EOS

    assert_equal output, pipe_output("#{bin}/git-credential-libsecret get", input, 1)
  end
end
