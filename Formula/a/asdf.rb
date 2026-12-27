class Asdf < Formula
  desc "Extendable version manager with support for Ruby, Node.js, Erlang & more"
  homepage "https://asdf-vm.com/"
  url "https://github.com/asdf-vm/asdf/archive/refs/tags/v0.20.3.tar.gz"
  sha256 "acb63c6caacff74d6047b3baf3ebdd6b7678922ffc39d2f7bb51a67d04f289fa"
  license "MIT"
  head "https://github.com/asdf-vm/asdf.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "96af9f9f01fef46aef50e2be8b9ca748ee3cb72fc6042880733a0b1d68e8be45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2063135bd745b22805297655e04147ebb1eb1b128a9ab1347d07f5967a210cbc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2063135bd745b22805297655e04147ebb1eb1b128a9ab1347d07f5967a210cbc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2063135bd745b22805297655e04147ebb1eb1b128a9ab1347d07f5967a210cbc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1d42d0dee524dcefba238f6e95d4509c16084c5f7b8619d373ce5051e056bd97"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a6edcb34b435f23afde2109cf438acb8057e91d3ff2c5c13bb45f101cad8c78f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # fix https://github.com/asdf-vm/asdf/issues/1992
    # relates to https://github.com/Homebrew/homebrew-core/issues/163826
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/asdf"
    generate_completions_from_executable(bin/"asdf", "completion")
    libexec.install Dir["asdf.*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/asdf version")
    assert_match "No plugins installed", shell_output("#{bin}/asdf plugin list 2>&1")
  end
end
