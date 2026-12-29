class Libpaper < Formula
  desc "Library for handling paper characteristics"
  homepage "https://github.com/rrthomas/libpaper"
  url "https://github.com/rrthomas/libpaper/releases/download/v2.3.1/libpaper-2.3.1.tar.gz"
  sha256 "4620df57f6c9f1c95f80da63c556cb01ffbb57a77ee123f744cf97cd65f5aa84"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3f0d3843005d351993821b7b070005d960af9aca1e663ad35b4a753003aafb46"
    sha256 arm64_golden_gate: "695e663294b5fa28087b66dd6c096160f7d2b71c135baa04b3cdbff4e3fa0879"
    sha256 arm64_tahoe:       "67f29890fb7c3c6ad6f6c9b8a8324922646164c802395dfbe3de8a9e59ea8304"
    sha256 arm64_sequoia:     "afd25648301a64cc5e999d5dd7e1fe95eba3d5a4f965682ba9756b615db231f0"
    sha256 arm64_linux:       "ac0b1d7b0c2c3373d9bc02bd756156d5760034ba90c30bb39da6b65779bcc4de"
    sha256 x86_64_linux:      "f689dcbb90c8186eba8e6a9d2c3d8251be031096ae0a382eda03dbe38eb35d59"
  end

  depends_on "help2man" => :build

  deny_network_access!

  def install
    system "./configure", *std_configure_args, "--sysconfdir=#{etc}"
    system "make", "install"
  end

  test do
    assert_match "A4: 210x297 mm", shell_output("#{bin}/paper --all")
    assert_match "paper #{version}", shell_output("#{bin}/paper --version")

    (testpath/"test.c").write <<~C
      #include <paper.h>
      int main()
      {
        enum paper_unit unit;
        int ret = paperinit();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lpaper", "-o", "test"
    system "./test"
  end
end
