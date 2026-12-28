class Kyua < Formula
  desc "Testing framework for infrastructure software"
  homepage "https://github.com/freebsd/kyua"
  url "https://github.com/freebsd/kyua/releases/download/kyua-0.16.0/kyua-0.16.0.tar.gz"
  sha256 "5f9ba0f070cd357dbc4371585c3b7533bd95da4a7a2436fd1e09f6d15ce19bf1"
  license "BSD-3-Clause"
  head "https://github.com/freebsd/kyua.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e41597cadc0cb377b3ecbc350a2bf668e9e5c6b531d04b8cb8d6aaf034b0d010"
    sha256 arm64_golden_gate: "023e0107c801a01430114fcb6f234515ba2e997fe7c02364e2a1c2e568466d19"
    sha256 arm64_tahoe:       "f7368196cbdd09a90f83d3aa339826300f4b570a95c884e14e32bb1aa0458400"
    sha256 arm64_sequoia:     "b5f2b37d24631bdb6512637f9a9bfe1cb457f0b013b3c552938dc6295e525a91"
    sha256 arm64_linux:       "e12c43fbaf89def4ebf4b3851efc5f47c74a08cbbaa5ee0c2d1e18cbfb9a9110"
    sha256 x86_64_linux:      "87620454be19bd8ea2901a0477b3bb87d1148b9f0ddac73bf3ce175ef7528873"
  end

  depends_on "pkgconf" => [:build, :test]
  depends_on "atf"
  depends_on "lua"
  depends_on "lutok"

  uses_from_macos "sqlite"

  deny_network_access!

  def install
    ENV.append "CPPFLAGS", "-I#{formula_opt_include("lua")}/lua"

    system "./configure", *std_configure_args,
                          "--disable-silent-rules",
                          "--enable-atf"
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    kyuafile = testpath/"Kyuafile"
    kyuafile.write <<~KYUA
      syntax(2)

      test_suite("sanity_check")

      atf_test_program{name="atf_test"}
      plain_test_program{name="plain_test"}
      tap_test_program{name="tap_test"}
    KYUA

    atf_test_c = testpath/"atf_test.c"
    atf_test_c.write <<~C
      #include <atf-c.h>

      ATF_TC_WITHOUT_HEAD(tc1);
      ATF_TC_BODY(tc1, tc)
      {
        int i = 2;
        ATF_REQUIRE_EQ(i * 2, 4);
      }

      ATF_TP_ADD_TCS(tp)
      {
        ATF_TP_ADD_TC(tp, tc1);

        return atf_no_error();
      }
    C

    flags = shell_output("pkgconf --cflags --libs atf-c").chomp.split
    system ENV.cc, atf_test_c, "-o", "atf_test", *flags

    plain_test = testpath/"plain_test"
    plain_test.write <<~SH
      #!/bin/sh
      echo "this is a plain test that always passes"
    SH
    plain_test.chmod(0555)

    tap_test = testpath/"tap_test"
    tap_test.write <<~SH
      #!/bin/sh
      echo "1..2"
      echo "ok 1"
      echo "not ok 2 # SKIP: demonstrates that not ok + SKIP => does not fail"
    SH
    tap_test.chmod(0555)

    system bin/"kyua", "test", "-k", kyuafile
  end
end
