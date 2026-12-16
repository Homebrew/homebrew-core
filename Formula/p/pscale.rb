class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.365.0.tar.gz"
  sha256 "033ef65addc21beb5de84b47730ad48c74560386a18631d7bb370317bd7fc5ce"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "5ea300707418fe52632e7e2e245bfccac300aa2d7f998a9ed92f8c8f798f50f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f91526e4263c57cb431a2b9634581aa7a5b2a94610c7d213cda38cb9dd427fbe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91133e52c3987a542f16bed48771f3fd517dde5c8b53ea9284284d7cd8bf3306"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a46807ad5da08243afc0b7faaa2e0e2fdd6a71458d4aed4e97b320d87dd21d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fba13e00891cfc3f7216e79a7a11dbcfb7a4fdb74bdfefbdde83cb262c8c3f03"
    sha256 cellar: :any,                 x86_64_linux:      "d8cbdd55ef03209583503493f5a806f9be4e3ce51577316b4924f86891b64032"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pscale"

    generate_completions_from_executable(bin/"pscale", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pscale version")

    assert_match "Error: not authenticated yet", shell_output("#{bin}/pscale org list 2>&1", 2)
  end
end
