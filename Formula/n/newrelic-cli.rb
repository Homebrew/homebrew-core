class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.8.tar.gz"
  sha256 "97ab7a3c72800b09eec9ea17cc0de80c76ad19599752c900443db6c00414d27e"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "25fb2dadd388b772aa38dbf16cba9dd68e13440822c276802a1617b407abdce7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55972ff379e4bb645d5282ebebebae009b799c5a49af923c19c3258bb02600e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5442f86654f8cba2ed20e48adb7a64cff15fe8d5ee762860195f3ea82482a494"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "103692f4c62e8a7f0d32353566afae008bf80903572c69986989017dff702429"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "023aa79d0bafa970d7404c311801bea6522dddc0ffd03118aa54e8894bba05a0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "84d578004e79d3e93361c0062b870880d9d415b3e850b84eefa79a87a99e4942"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["PROJECT_VER"] = version
    system "make", "compile-only"
    bin.install "bin/#{OS.kernel_name.downcase}/newrelic"

    generate_completions_from_executable(bin/"newrelic", "completion", "--shell")
  end

  test do
    output = shell_output("#{bin}/newrelic config list")

    assert_match "loglevel", output
    assert_match "plugindir", output
    assert_match version.to_s, shell_output("#{bin}/newrelic version 2>&1")
  end
end
