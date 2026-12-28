class Convox < Formula
  desc "Command-line interface for the Convox PaaS"
  homepage "https://convox.com/"
  url "https://github.com/convox/convox/archive/refs/tags/3.26.3.tar.gz"
  sha256 "f10d74576e3ebcc08442077a214181f5c02d0a9a46b385e5204cf663ec912e6a"
  license "Apache-2.0"
  version_scheme 1
  head "https://github.com/convox/convox.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "821bf34e8ba19e0c0ac902fc40d33bde7af10367bec196b645bd2a78c20f05fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "379d02b1cdfee0f1d87a736acc35a1afb609556952c7656a9a05921486791bcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d65472ce30f7b8544e79dfe2f72c3e3490d474c29d4e72a1e36a6da90fe99a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c303161623b370307206aa59141b3a99cc22295b953c30a0dd8cb6df12b0025e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "660ce80e81847ecec403fcc30fcf8463809793c298da9427195d6655063c144e"
    sha256 cellar: :any,                 x86_64_linux:      "f5afece6b4034e0b8eb3419f72c9593207866a3ab3a661e60f957c161dd1ab96"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "systemd" # for libudev
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", "-mod=readonly", *std_go_args(ldflags:), "./cmd/convox"
  end

  test do
    assert_equal "Authenticating with localhost... ERROR: invalid login\n",
      shell_output("#{bin}/convox login -t invalid localhost 2>&1", 1)
  end
end
