class Flowpipe < Formula
  desc "Cloud scripting engine"
  homepage "https://flowpipe.io"
  url "https://github.com/turbot/flowpipe/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "dc93f67012416d71be17b39546a4ee95ce961a3ca0aff17b8f1588033897d323"
  license "AGPL-3.0-only"
  head "https://github.com/turbot/flowpipe.git", branch: "develop"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "95fa4007821ecda64536c1380767916359a7f72d0b98dcf78dedf8d49800fc77"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92fb7caba66bf08e6c37a4cec85fefe2f0f8f187072b465d67d423460f4c017a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f95957799fe750b34a278ff111e3cab3a96cfe8ed5b69e024e7bf9bd3fb1db03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c52d873a772c14f6fb8c0d33370e2b0adebc6c324f3661ac78e721181538ea55"
    sha256 cellar: :any,                 arm64_linux:       "e5b9525ac5c0a684c5672a297da233f382a11341a7112e7ea96a28796379108d"
    sha256 cellar: :any,                 x86_64_linux:      "3f49bd46596a360f0dd15cdc69c0a4bee804598edb8d99eee127575103a760c0"
  end

  depends_on "corepack" => :build # for newer yarn
  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    ENV["COREPACK_ENABLE_DOWNLOAD_PROMPT"] = "0"

    cd "ui/form" do
      system "yarn", "install", "--immutable"
    end
    system "go", "mod", "download"
  end

  def install
    cd "ui/form" do
      system "yarn", "build"
    end

    # Workaround to avoid patchelf corruption when cgo is required (for go-sqlite3)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    ldflags = %W[
      -X main.version=#{version}
      -X version.buildTime=#{time.iso8601}
      -X version.commit=#{tap.user}
      -X version.builtBy=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["FLOWPIPE_INSTALL_DIR"] = testpath/".flowpipe"
    ENV["FLOWPIPE_CONFIG_PATH"] = testpath

    (testpath/"flowpipe_config.yml").write <<~YAML
      workspace:
        path: "#{testpath}/workspace"
      mods: []
    YAML

    output = shell_output("#{bin}/flowpipe mod list")
    assert_match "No mods installed.", output

    assert_match version.to_s, shell_output("#{bin}/flowpipe -v")
  end
end
