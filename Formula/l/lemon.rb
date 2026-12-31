class Lemon < Formula
  desc "LALR(1) parser generator like yacc or bison"
  homepage "https://www.hwaci.com/sw/lemon/"
  url "https://www.sqlite.org/2026/sqlite-src-3550000.zip"
  version "3.55.0"
  sha256 "253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    rebuild 1
    manifest_sha256 "b34c00ca4622a5f500e290f2286771a897fe3b86158acabdd900a458fb4e173a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74e906376de49ad9998069aed9b429fa67006816e771be7fea68389c8746469f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d6d07ce41d8812ae5ae72daf801f825c17d05d54c68375e3a41555d42caebab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dfb9537593dad8c7db102eb8dbae81ee858da62de1e37181449496d7c1f10b3a"
    sha256 cellar: :any,                 arm64_linux:       "7bd9a57d859850e5fc94fd69e0b0eb93736a5ed26b86b1b2d41f2c9bce28dfc2"
    sha256 cellar: :any,                 x86_64_linux:      "66c835d86fb13255bb15d50fac9e5366ff4b086ef0375b95d336eb2a348cf9aa"
  end

  # Submitted the patch via email to the upstream
  patch :DATA

  deny_network_access!

  def install
    system ENV.cc, "-o", "lemon", "tool/lemon.c"

    # Lemon searches beside the executable for its default parser template.
    libexec.install "lemon", "tool/lempar.c"
    bin.write_exec_script libexec/"lemon"
    pkgshare.install_symlink libexec/"lempar.c"
    pkgshare.install "test/lemon-test01.y"
    doc.install "doc/lemon.html"
  end

  test do
    system bin/"lemon", "-d#{testpath}", "#{pkgshare}/lemon-test01.y"
    system ENV.cc, "lemon-test01.c"
    assert_match "tests pass", shell_output("./a.out")
  end
end

__END__
diff --git a/test/lemon-test01.y b/test/lemon-test01.y
index 0fd514f..67a3752 100644
--- a/test/lemon-test01.y
+++ b/test/lemon-test01.y
@@ -54,8 +54,8 @@ all ::=  error B.
     Parse(&xp, 0, 0);
     ParseFinalize(&xp);
     testCase(200, 1, nSyntaxError);
-    testCase(210, 1, nAccept);
-    testCase(220, 0, nFailure);
+    testCase(210, 0, nAccept);
+    testCase(220, 3, nFailure);
     nSyntaxError = nAccept = nFailure = 0;
     ParseInit(&xp);
     Parse(&xp, TK_A, 0);
@@ -64,7 +64,7 @@ all ::=  error B.
     ParseFinalize(&xp);
     testCase(200, 1, nSyntaxError);
     testCase(210, 0, nAccept);
-    testCase(220, 0, nFailure);
+    testCase(220, 2, nFailure);
     if( nErr==0 ){
       printf("%d tests pass\n", nTest);
     }else{
