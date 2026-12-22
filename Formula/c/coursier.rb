class Coursier < Formula
  desc "Pure Scala Artifact Fetching"
  homepage "https://get-coursier.io/"
  url "https://github.com/coursier/coursier/releases/download/v2.1.27/coursier.jar"
  sha256 "8d1e0d684a55c09828b7afda481139472d87a18e0544bb875e2e5e3e300f64b3"
  license "Apache-2.0"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6fbbffae9b2d1dd58945500be4fef554533574d0555a53ace7ff90b8a70cbdee"
    sha256 cellar: :any_skip_relocation, all: "3f307428d6edf316003c0b10e2e0ff1d5309ec71c3ecbe04836e4b7d9222a456"
  end

  depends_on "openjdk"

  allow_network_access! :test

  def install
    (libexec/"bin").install "coursier.jar"
    chmod 0755, libexec/"bin/coursier.jar"
    (bin/"coursier").write_env_script libexec/"bin/coursier.jar", Language::Java.overridable_java_home_env

    generate_completions_from_executable("bash", bin/"coursier", "completions", shells: [:bash, :zsh])
  end

  test do
    system bin/"coursier", "list"
    assert_match "scalafix", shell_output("#{bin}/coursier search scalafix")
  end
end
