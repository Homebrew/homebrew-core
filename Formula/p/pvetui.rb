class Pvetui < Formula
  desc "Terminal UI for Proxmox VE"
  homepage "https://pvetui.org"
  url "https://github.com/devnullvoid/pvetui/releases/download/v1.4.6/pvetui_1.4.6_source.tar.gz"
  sha256 "ec439af00aef39df881054788f1418ea41bea0e903ce3e9341cd52f2b772c02f"
  license "MIT"
  head "https://github.com/devnullvoid/pvetui.git", branch: "master"

  bottle do
    manifest_sha256 "a20b1a11e1fa659303c37e9d1c0fa06fc3f1089ecac4bc057652348d27631c73"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5abdb912f96efdc3fa3801bd116524289eeafb3f318803b8036689ffbf9da0d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5abdb912f96efdc3fa3801bd116524289eeafb3f318803b8036689ffbf9da0d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5abdb912f96efdc3fa3801bd116524289eeafb3f318803b8036689ffbf9da0d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f3dc97cc89531e03e49403e5185ebfd39e9d347ac725ab77da41d66c58fc8583"
    sha256 cellar: :any,                 x86_64_linux:      "58586339693f2f7b079fca3e841f1c1ad151abeebd29e03f58659c79795b8c16"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/devnullvoid/pvetui/internal/version.version=#{version}
      -X github.com/devnullvoid/pvetui/internal/version.commit=#{tap.user}
      -X github.com/devnullvoid/pvetui/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pvetui"
  end

  test do
    assert_match "It looks like this is your first time running pvetui.", pipe_output(bin/"pvetui", "n")
    assert_match version.to_s, shell_output("#{bin}/pvetui --version")
  end
end
