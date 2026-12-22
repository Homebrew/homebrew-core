class Tt < Formula
  desc "Command-line utility to manage Tarantool applications"
  homepage "https://github.com/tarantool/tt"
  url "https://github.com/tarantool/tt/releases/download/v3.0.0/tt-3.0.0-complete.tar.gz"
  sha256 "a25384b76951b3bb235b0d3bdd61dc4b77b26e633fac02187189128f6b30a47f"
  license "BSD-2-Clause"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fdf0dc0a80b5d4c348ff60aa1d20dd6f5f19ab36cd15d7d29e0d3ec38985b1a4"
    sha256 cellar: :any, arm64_golden_gate: "9694f67967680ecebea4000714480e10475a3054d37493c4d8a81354d36c326a"
    sha256 cellar: :any, arm64_tahoe:       "bfc268d707eeae7e744409fc0bfdfdf65b70789ff87bde2fca9c04f01f03223a"
    sha256 cellar: :any, arm64_sequoia:     "6b5b38605df471764581df34a1ccdbb1aea7e2aa69375606d4736a7d04c3dfcc"
    sha256 cellar: :any, arm64_linux:       "fad548c6da74858fd3d07dda709801bbfedd2ba848245d707598caf00d67091b"
    sha256 cellar: :any, x86_64_linux:      "99e751d523efde9ca9517ab93ee71a83fb7baf9791cc51b2ea872856cf50c0b1"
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
  end

  def install
    ENV["TT_CLI_BUILD_SSL"] = "openssl"
    system "mage", "build"
    bin.install "tt"

    # Avoid bash completion being manually sourced due to
    # https://docs.brew.sh/Shell-Completion#bash
    generate_completions_from_executable(bin/"tt", "completion")
    (share/"bash-completion/completions").install bash_completion.children
  end

  test do
    system bin/"tt", "create", "single_instance", "--name", "test_app", "-f", "--non-interactive", "-d", testpath
    assert_path_exists testpath/"test_app/init.lua"
  end
end
