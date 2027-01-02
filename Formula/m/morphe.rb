class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "7443fd64818b7f221b20875878db18b9eb5e78c293dd1d356150247599d7c06f"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "d2ecfaa5f26240a421d37c756184f9acdcb1417cb8db494141ba452293729a9c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eaa119f25d1e928e18243e85ef941b9b58349af4a9c3567c1443fb02deb9529e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaa119f25d1e928e18243e85ef941b9b58349af4a9c3567c1443fb02deb9529e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eaa119f25d1e928e18243e85ef941b9b58349af4a9c3567c1443fb02deb9529e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "516e23cf91e5fdcdadd7163f4294c6e493f2c2ce8eba0465e462b52d70e37aa5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "516e23cf91e5fdcdadd7163f4294c6e493f2c2ce8eba0465e462b52d70e37aa5"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.10.0.tar.gz"
    sha256 "8d7c3ea9f74d72e7f27e10b11cf11afb0fe7c5bc8cd064a3635308a543d8ab36"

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
