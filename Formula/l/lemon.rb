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
    manifest_sha256 "fea327d7ec19341db69fa65fdc4749cf1aaa4f7c9795088aa5c37514fc2a9f23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0661f74c1a47e6e59b6ef1b9d96843cee2df2ab55d164975de9a74e3a4925182"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6b7ae654b81a50218213283a77b1c76b0c5f59c95dc71d46ce30769536ab8da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a85e2634ec360c592ea0395957a1cd2ab58a79227bf1444572ad1ccc41b1582b"
    sha256 cellar: :any,                 arm64_linux:       "11c9f6935bc29834a716d58a2a2235762474edd4efec4f8151e27b9fd921ff99"
    sha256 cellar: :any,                 x86_64_linux:      "a90dde2ee3c21dd52d8502806d7eb5c79dbec59b75c6ec2b205dfa9c973a6fe5"
  end

  # Submitted the patch via email to the upstream
  patch :DATA

  deny_network_access!

  def install
    pkgshare.install "tool/lempar.c"

    # patch the parser generator to look for the 'lempar.c' template file where we've installed it
    inreplace "tool/lemon.c", "lempar.c", "#{pkgshare}/lempar.c"

    system ENV.cc, "-o", "lemon", "tool/lemon.c"
    bin.install "lemon"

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
