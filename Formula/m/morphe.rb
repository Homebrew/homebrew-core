class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "25809adecdd7e8fb7d3aaac9f6c53d7d482c05d8a1c0fac42050d1d56c35f3a1"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "defc392f24e84837f2395c5a546150b1209f63f6b8154edbb826a24a7f0f91d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbaeef462cee1768b7d8a29b4d3017d214ca4a2ec935c942a9c7a3db04dc993d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cbaeef462cee1768b7d8a29b4d3017d214ca4a2ec935c942a9c7a3db04dc993d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbaeef462cee1768b7d8a29b4d3017d214ca4a2ec935c942a9c7a3db04dc993d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "90aef1d75933ebc93349558d9939409e26c4c8f0777cc32a67a99343f1a0e15c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "90aef1d75933ebc93349558d9939409e26c4c8f0777cc32a67a99343f1a0e15c"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.7.0.tar.gz"
    sha256 "b72d1645ccab87b40ca2a6c22b7d6cbf569ca02db5692848fa09f7d3c43a8335"

    livecheck do
      url "https://raw.githubusercontent.com/MorpheApp/morphe-desktop/refs/tags/v#{LATEST_VERSION}/gradle/libs.versions.toml"
      regex(/^morphe-patcher\s*=\s*"([^"]+)"/)
    end
  end

  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home

    # Build the patcher from source because its published package requires GitHub authentication.
    resource("morphe-patcher").stage buildpath/"morphe-patcher"
    inreplace "settings.gradle.kts", 'file("../$libraryPath")', 'file("$libraryPath")'

    # Keep public dependencies on public repositories; Morphe components are built locally above.
    inreplace "build.gradle.kts", "credentials {", 'content { includeGroup("app.morphe") }; credentials {'

    # Use Homebrew's JDK instead of downloading a separate toolchain.
    inreplace "build.gradle.kts", "jvmToolchain(21)", ""

    system "gradle", "--no-daemon", "-Pkotlin.jvm.target.validation.mode=ignore", "shadowJar"

    libexec.install "build/libs/morphe-desktop-#{version}-all.jar" => "morphe.jar"
    (bin/"morphe").write <<~SH
      #!/bin/bash
      export JAVA_HOME="${JAVA_HOME:-#{formula_opt_prefix("openjdk")}}"
      export MORPHE_DATA_DIR="${MORPHE_DATA_DIR:-#{var}/morphe}"
      exec "${JAVA_HOME}/bin/java" -jar "#{libexec}/morphe.jar" "$@"
    SH
  end

  test do
    data_dir = testpath/"morphe-data"
    (data_dir/"patches").mkpath
    (data_dir/"patches/stale.mpp").write "cached patch"
    output = shell_output("MORPHE_DATA_DIR=#{data_dir} #{bin}/morphe utility clear-cache 2>&1")
    assert_match "Cache cleared", output
    refute_path_exists data_dir/"patches/stale.mpp"
  end
end
