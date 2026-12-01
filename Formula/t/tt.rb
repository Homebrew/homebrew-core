class Tt < Formula
  desc "Command-line utility to manage Tarantool applications"
  homepage "https://github.com/tarantool/tt"
  url "https://github.com/tarantool/tt/releases/download/v2.16.0/tt-2.16.0-complete.tar.gz"
  sha256 "3438d3c4d54ad960ca89b423a8aa18cd6db1248219f5b9d6d1113f4857e44f16"
  license "BSD-2-Clause"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7000ca32bc5cbe8744d9aff9334808c96ee2c086d10ffad8e4bb5e3747d1108e"
    sha256 cellar: :any, arm64_golden_gate: "fc4fb7a2d3f383ec73696706b5d3163cb1e54491c9975655633262d8bac3d201"
    sha256 cellar: :any, arm64_tahoe:       "76614eb8e2c0ebba9c738502113abc6191166e9e827a765809b188d813b09a7c"
    sha256 cellar: :any, arm64_sequoia:     "a772a68a297291e09b94f6cb0f492674f561443a9b71d9b6acaa9d544a7b16af"
    sha256 cellar: :any, arm64_linux:       "8281fa34ee36cea0951c8193358404f99238d6cd7e0c7a46b2716cf3a0308d37"
    sha256 cellar: :any, x86_64_linux:      "bc51d02f09fce15c2b4b62435dcabbb34f7003effa98cca5675d9bdc3cd24370"
  end

  depends_on "go" => :build
  depends_on "mage" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@3"

  uses_from_macos "curl"
  uses_from_macos "unzip"
  uses_from_macos "zip"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "go", "mod", "download", "-C", "cli/cartridge/third_party/cartridge-cli"
  end

  def install
    ENV["TT_CLI_BUILD_SSL"] = "shared"
    system "mage", "build"
    bin.install "tt"
    (etc/"tarantool").install "package/tt.yaml.default" => "tt.yaml"

    # Avoid bash completion being manually sourced due to
    # https://docs.brew.sh/Shell-Completion#bash
    generate_completions_from_executable(bin/"tt", "completion")
    (share/"bash-completion/completions").install bash_completion.children
  end

  test do
    system bin/"tt", "init"
    system bin/"tt", "create", "cartridge", "--name", "cartridge_app", "-f", "--non-interactive", "-d", testpath
    assert_path_exists testpath/"cartridge_app/init.lua"
  end
end
