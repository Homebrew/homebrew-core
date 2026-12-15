class GoSizeAnalyzer < Formula
  desc "Analyzing the dependencies in compiled Golang binaries"
  homepage "https://gsa.zxilly.dev/"
  url "https://github.com/Zxilly/go-size-analyzer/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "6a1f942df8d6f320cd0ed39467a5a2b1975e18eb55b882ce55f0edeb28b88fa1"
  license "AGPL-3.0-only"
  head "https://github.com/Zxilly/go-size-analyzer.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2262a59690f2e861d7947eb26aa15089f5a1aeacc08c3e580097476ecfcc30a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2cbf145bea30bc89480de6e97cfbd450c8e72044cdb5f783f69795a9c125995"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4630aa7d193522d54911675d5794505640a57a71b8bc221bb68402566f483540"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c845a41072537a2c7d7578f54474b3912ca85e2a16c74f384a89f950562256a4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "80d57a255382241e55ef6a7406a27d9e7720653bfdb82ef290a87f61cad15986"
    sha256 cellar: :any,                 x86_64_linux:      "e0128d2ea9d760b75835a35c0a8dfdd205e9f3e4ed12ba9e3df3d5566a2946dd"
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
