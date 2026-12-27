class Dafny < Formula
  desc "Verification-aware programming language"
  homepage "https://github.com/dafny-lang/dafny/blob/master/README.md"
  url "https://github.com/dafny-lang/dafny/archive/refs/tags/v4.11.0.tar.gz"
  sha256 "05417a2250cea13494318a60d86bd0dc6d9622bd625d9f4fbeb42854462e6798"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0574ecd3fef72decdd3f18e3d068f5e5c5f12a5415a2414c7ea6a8e396c6c1ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "888a55cc59aad5be9c86602559b1a062b19fe6fa6f0b2c78325f05f47369162f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e05c17dd373fc4990bfdbb912d8fa47eb1981a5fd34ec150283f53eddaa0c9e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "296346300fcb84014e88bcd5e6a43a3f59c1f5b90f6c4f9c9ff5e6664459f104"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "399f9dc444e83573e736e553df66faeb0c492abe5efc5d547c64b6f5732825e4"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "212a957c6cff6a2b3709544c5ed25d75231aa25cd7c46f0dd2b4b7407add8b8f"
    sha256 cellar: :any_skip_relocation, sonoma:            "e8ee8d3e51738626a0f1ec731d0f8616310c13028b9557b792eea2078c1c7d97"
    sha256 cellar: :any_skip_relocation, ventura:           "531c8d8608f45143c240ebcdb7c7bc92a47cf23d20b972f9d0d435318198a569"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61c5799971f66478103d85b42562172496531a3aa2e8e8566befc75079bb7154"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "af77022b146755d7d3504323a153d62fd2d234fd23b831884555d1d6a037e16f"
  end

  # Aligned to .NET dependency. Can remove if updated to latest .NET
  deprecate! date: "2026-11-10", because: "needs end-of-life .NET 8"
  disable! date: "2027-11-10", because: "needs end-of-life .NET 8"

  # Upstream uses v8 and v9 is not yet compatible
  depends_on "gradle@8" => :build
  depends_on "openjdk" => [:build, :test]

  depends_on "dotnet@8"
  depends_on "z3"

  # Gradle needs to start a localhost server which network sandbox blocks
  allow_network_access! [:build, :test]

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath
    # Use our `gradle` to build rather than wrapper which uses its own copy
    rm("Source/DafnyRuntime/DafnyRuntimeJava/gradlew")
    inreplace "Source/DafnyRuntime/DafnyRuntime.csproj", 'Command="./gradlew ', 'Command="gradle '
    # Maven Central returns 429 Too Many Requests to CI runners, so use Google's mirror instead
    inreplace "Source/DafnyRuntime/DafnyRuntimeJava/build.gradle",
              "https://repo.maven.apache.org/maven2",
              "https://maven-central.storage-download.googleapis.com/maven2"

    system "make", "exe"
    libexec.install Dir["Binaries/*", "Scripts/quicktest.sh"]

    dotnet_bin = dep("dotnet").opt_bin
    (bin/"dafny").write <<~BASH
      #!/bin/bash
      exec "#{dotnet_bin}/dotnet" "#{libexec}/Dafny.dll" "$@"
    BASH
  end

  test do
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which test containers may lack
    ENV["XDG_RUNTIME_DIR"] = testpath

    (testpath/"test.dfy").write <<~DAFNY
      method Main() {
        var i: nat :| true;
        assert i as int >= -1;
        print "hello, Dafny\\n";
      }
    DAFNY
    assert_equal "\nDafny program verifier finished with 1 verified, 0 errors\n",
                  shell_output("#{bin}/dafny verify #{testpath}/test.dfy")
    assert_equal "\nDafny program verifier finished with 1 verified, 0 errors\nhello, Dafny\n",
                  shell_output("#{bin}/dafny run #{testpath}/test.dfy")

    ENV["JAVA_HOME"] = Language::Java.java_home
    assert_match(/^\nDafny program verifier finished with 1 verified, 0 errors\n(.*\n)*hello, Dafny\n$/,
                 shell_output("#{bin}/dafny run --target:java #{testpath}/test.dfy"))
  end
end
