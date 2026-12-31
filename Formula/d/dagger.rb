class Dagger < Formula
  desc "Portable devkit for CI/CD pipelines"
  homepage "https://dagger.io"
  url "https://github.com/dagger/dagger/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "7a218a1a239db70169d70ab8cbba74e4c4da5fedab3cb0f9912ffa72c46096b1"
  license "Apache-2.0"
  head "https://github.com/dagger/dagger.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4e7b332852d3571c766256bda1075750920cd4addd13e243fc9d1099675cd348"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f1cc3dda1fd888ae6b47d52f032973531713af138cd3a556d663813d62dbdca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f1cc3dda1fd888ae6b47d52f032973531713af138cd3a556d663813d62dbdca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f1cc3dda1fd888ae6b47d52f032973531713af138cd3a556d663813d62dbdca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c3270d50e64ae547ff6e0b7f067aa6a62550ebaaed7275964f53f2e3c3ea90c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7af61b904fc171d4758219c7d9d8a03e60ba76b1b293b20cc9b22fc2ae1fc8ab"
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
