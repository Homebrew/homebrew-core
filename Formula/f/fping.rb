class Fping < Formula
  desc "Scriptable ping program for checking if multiple hosts are up"
  homepage "https://fping.org/"
  url "https://fping.org/dist/fping-5.6.tar.gz"
  sha256 "fb5a15e1ad5ce8f287383d985ba18818c83d2460c7a5df4f65b2362300035d93"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?fping[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c7cc8c44bee6dc12d8c54f2788f4c717a763b0887f17d77396211ec5c6fcfe18"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9eedc8649137ed174ee35203323266f820252dd24de1cac8312c2e2ccfb3db6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e88971707ed4accf58b2fc58320c6ac50ef9c00ab61777480d8c64620349a638"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bdfde14a6a2027fce889628a0807c3b4f9b0b3b52b374b666bc63d937a6754a2"
    sha256 cellar: :any,                 arm64_linux:       "a136e8179187c630350cfdb42b362a110aafed434732f6666726cf594d9849ba"
    sha256 cellar: :any,                 x86_64_linux:      "d158f42ca5f0a41990505a29a1feacd4575044408338128524cc3bb35ee1cc07"
  end

  head do
    url "https://github.com/schweikert/fping.git", branch: "develop"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  allow_network_access! :test

  def install
    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args, "--sbindir=#{bin}"
    system "make", "install"
  end

  test do
    assert_match "Version #{version}", shell_output("#{bin}/fping --version")
    assert_match "Probing options:", shell_output("#{bin}/fping --help")
    assert_equal "127.0.0.1 is alive", shell_output("#{bin}/fping -4 -A localhost").chomp
  end
end
