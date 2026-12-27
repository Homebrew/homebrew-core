class Parca < Formula
  desc "Continuous profiling for analysis of CPU and memory usage"
  homepage "https://www.parca.dev/"
  url "https://github.com/parca-dev/parca/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "08ca4d664f1149a2b8a9695137d3eb69263e991ecf5e54df8a8219924f0d6b39"
  license "Apache-2.0"
  head "https://github.com/parca-dev/parca.git", branch: "main"

  bottle do
    manifest_sha256 "ccbb8a570b2ae112528ad4cdfe8d6fdce2e9fb14a79fdd9d98110cf933488841"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "846eef27ff433b6fed5a260f7cdecd323774c50c376920990370807ad882f516"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5e672a1e26d11ce48847d7f4d52c8a9250f04d0aaa56f628195398ff65812f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0cc457dda113b93e48500b1ca5f5e34e5afff9bee8cbd573f6ddbdc0d889a678"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "30b2cc2f7097c8512dca82238e87e9a98c0f128e23a5e8b8b5bc566af0b5c440"
    sha256 cellar: :any,                 x86_64_linux:      "1d1c26d171a97145a4b5c9fae5e7ac02cb2e71d7580d1c1ab8214fa37aa4a42f"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  deny_network_access!

  def fetch
    system "pnpm", "with", "current", "--dir", "ui", "install", "--frozen-lockfile"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "with", "current", "--dir", "ui", "run", "build"
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/parca"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parca --version")

    # server config, https://raw.githubusercontent.com/parca-dev/parca/cbfa19e032ee51fccd6ca9a5842129faeb27c106/parca.yaml
    (testpath/"parca.yaml").write <<~YAML
      object_storage:
        bucket:
          type: "FILESYSTEM"
          config:
            directory: "./data"
    YAML

    output_log = testpath/"output.log"
    with_test_process(bin/"parca", "--config-path=parca.yaml", [:out, :err] => output_log.to_s) do
      sleep 1
      assert_match "starting server", output_log.read
    end
  end
end
