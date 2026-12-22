class PvMigrate < Formula
  desc "CLI tool to migrate or backup/restore Kubernetes persistent volumes"
  homepage "https://github.com/utkuozdemir/pv-migrate"
  url "https://github.com/utkuozdemir/pv-migrate/archive/refs/tags/v3.9.0.tar.gz"
  sha256 "59a8dd97850573a86057a62fc820ff073b0705f6f7021f0f6492cb5316305b4a"
  license "Apache-2.0"
  head "https://github.com/utkuozdemir/pv-migrate.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "49b1145cb98d1c26dc251ffaa166642196f83550b44e937f0aefabf6bd75ffaa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a8b5a631f6ce687adfb50742612be788d9af1b1c7a8bd9e02638948c2a6dce3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b7d5903717cc18a86232efea69e3f8b2c2689edfd46e2e404fc97dde5445dcbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec37722c3cf05a02d6df7be899bb76386621d1591bd70c4648747797bf8ffa1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c6f73bbb7b6a385167b94fe79c3d98957d879f573ee1db0f2d830afda035835e"
    sha256 cellar: :any,                 x86_64_linux:      "881e33698c0f5229c9d24eef315944c20f321a4d4ec301b73a35fb1740e1479b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pv-migrate"

    generate_completions_from_executable(bin/"pv-migrate", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pv-migrate --version")
    output = shell_output("#{bin}/pv-migrate migrate 2>&1", 1)
    assert_match "source", output.downcase
  end
end
