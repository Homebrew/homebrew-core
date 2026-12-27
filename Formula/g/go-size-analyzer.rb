class GoSizeAnalyzer < Formula
  desc "Analyzing the dependencies in compiled Golang binaries"
  homepage "https://gsa.zxilly.dev/"
  url "https://github.com/Zxilly/go-size-analyzer/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "c0f52b96f5cafa4c0b4c34e3fafb805add14ef00a568d65392cd8d1fb6e5e019"
  license "AGPL-3.0-only"
  head "https://github.com/Zxilly/go-size-analyzer.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4af3f6a336b41971cc6ae277504ffcdc07508cf4713053a0e7009183623e5476"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0372ebc5832bd6ed097aa67e6dd526df4f59e52146efda7a0c2b617fd1ae3b48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3314bfa25a07f078dae8174f3ce7f34c991ef876b565a5747170c6668ae77b01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "962a23863d24648dadcf720656e216a002d2c6e271e4bb1422bebe1049ca3643"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ed4ca7d86e7c1e54c75181b99437448f74e4838a1ada0bc6fa0f13cbcc167319"
    sha256 cellar: :any,                 x86_64_linux:      "e30ef7fe0d0829e17ab24d2a450ab61315c5765991d56ad03c06b4d1795e746f"
  end

  depends_on "go" => [:build, :test]
  depends_on "node" => :build
  depends_on "pnpm@10" => :build # frozen build (default on CI) needs upstream changes for pnpm 11

  conflicts_with "gwenhywfar", because: "both install `gsa` binaries"

  deny_network_access!

  def fetch
    # Prevent pnpm from downloading another copy due to `packageManager` feature
    odie "Switch to `pnpm with current`!" if deps.map(&:name).exclude?("pnpm@10")
    (buildpath/"ui/pnpm-workspace.yaml").write <<~YAML
      managePackageManagerVersions: false
    YAML

    system "pnpm", "--dir", "ui", "fetch"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "--offline", "--dir", "ui", "install", "--frozen-lockfile"
    system "pnpm", "--dir", "ui", "build:ui"

    mv "ui/dist/webui/index.html", "internal/webui/index.html"

    # Set experimental feature for go
    ENV["GOEXPERIMENT"] = "jsonv2"

    ldflags = %W[
      -X github.com/Zxilly/go-size-analyzer.version=#{version}
      -X github.com/Zxilly/go-size-analyzer.buildDate=#{time.iso8601}
      -X github.com/Zxilly/go-size-analyzer.dirtyBuild=false
    ]

    system "go", "build", *std_go_args(ldflags:, tags: "embed", output: bin/"gsa"), "./cmd/gsa"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gsa --version")

    (testpath/"hello.go").write <<~GO
      package main

      func main() {
        println("Hello, World")
      }
    GO

    system "go", "build", testpath/"hello.go"

    output = shell_output("#{bin}/gsa #{testpath}/hello 2>&1")
    assert_match "runtime", output
    assert_match "main", output
  end
end
