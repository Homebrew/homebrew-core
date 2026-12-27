class Ansifilter < Formula
  desc "Strip or convert ANSI codes into HTML, (La)Tex, RTF, or BBCode"
  homepage "http://andre-simon.de/doku/ansifilter/en/ansifilter.php"
  url "https://gitlab.com/saalen/ansifilter/-/archive/2.25/ansifilter-2.25.tar.bz2"
  sha256 "0983063e7897014105c6e6f9b86bfd465578facf9f8ddb63909d55bdb5285604"
  license "GPL-3.0-or-later"

  livecheck do
    url "http://andre-simon.de/zip/download.php"
    regex(/href=.*?ansifilter[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5ebbf69c2308a72f48a2efc7fe1b55b1f9dd49efd60df04dc3ed7f05d4035528"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "153912bc8747409a5d97bdb52cd5b264a7017d3542539d3780ea6321115f131d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1610c184dd194b87efc2e0573c1eb46e20ffff2702c4bfed58b19135514b3edc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1255bc3b7d32805fbcaea7c95a346459231263d841a4827d993c50a71b46e1ba"
    sha256 cellar: :any,                 arm64_linux:       "62253b12960a8c99aa5e732295efd97d4aa042a9381e6f1a3d6cac5f50b3eb90"
    sha256 cellar: :any,                 x86_64_linux:      "97ab207d7ad57fa8ea647579cdfec3b14947eca4a9901a02e279fbbbdb0cf3a5"
  end

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}"
    system "make", "PREFIX=#{prefix}", "install"
  end

  test do
    path = testpath/"ansi.txt"
    path.write "f\x1b[31moo"

    assert_equal "foo", shell_output("#{bin}/ansifilter #{path}").strip
  end
end
