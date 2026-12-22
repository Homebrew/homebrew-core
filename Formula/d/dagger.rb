class Dagger < Formula
  desc "Portable devkit for CI/CD pipelines"
  homepage "https://dagger.io"
  url "https://github.com/dagger/dagger/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "f2f8e98d026cde83928ffd872ee221ef9453043625e392c308649365912fdc8d"
  license "Apache-2.0"
  head "https://github.com/dagger/dagger.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bb7fd26dc213ec6bce3d5370ec5ee3490f86ba41ff28f631862847886c76465a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73d2b7eff93025125c92a465cdb23e09e08dce3fe5754ebcce04a9d21f675dc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73d2b7eff93025125c92a465cdb23e09e08dce3fe5754ebcce04a9d21f675dc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73d2b7eff93025125c92a465cdb23e09e08dce3fe5754ebcce04a9d21f675dc5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "73744bf68d8da148bb0dcc0c6613a979ae8f13ee64a2ce2656263c36cef40338"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "63fd2284dab480f4a27e9e6c3370d716a135e07d90fe1d7421c65e7637920fc2"
  end

  depends_on "go" => :build
  depends_on "docker" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = %W[
      -X github.com/dagger/dagger/engine.Version=v#{version}
      -X github.com/dagger/dagger/engine.Tag=v#{version}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dagger"

    generate_completions_from_executable(bin/"dagger", shell_parameter_format: :cobra)
  end

  test do
    ENV["DOCKER_HOST"] = "unix://#{testpath}/invalid.sock"

    assert_match version.to_s, shell_output("#{bin}/dagger version")

    output = shell_output("#{bin}/dagger query brewtest 2>&1", 1)
    assert_match "Dagger could not start the local engine using docker", output
  end
end
