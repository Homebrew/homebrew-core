class WhodbCli < Formula
  desc "Database management CLI with TUI interface, MCP server support, AI, and more"
  homepage "https://whodb.com/"
  license "Apache-2.0"

  stable do
    url "https://github.com/clidey/whodb/archive/refs/tags/0.141.0.tar.gz"
    sha256 "10f6c962c2dd05df0294fea66a6ff6f261da49c1a80d713099450424af07e523"

    resource "baml" do
      url "https://github.com/BoundaryML/baml/archive/refs/tags/0.226.3.tar.gz"
      sha256 "49e6863ba52eaacd8dbc08997e977923489940a97e23930c8802edb569476fcb"

      livecheck do
        url "https://raw.githubusercontent.com/clidey/whodb/#{LATEST_VERSION}/core/go.mod"
        regex(%r{github\.com/boundaryml/baml\s+v?(\d+(?:\.\d+)+)}i)
      end
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "68d67179a97c64fa8c6a8e10eb8bf110968d44e7a61bf18450af30d33ee907bb"
    sha256 cellar: :any, arm64_golden_gate: "1e730ae13871e20b52aee5d37cde73c59e567d1c5148110b486f0b7cf5f09279"
    sha256 cellar: :any, arm64_tahoe:       "0f7ed445f87e03586510beec27446330df6d7e0b64cae024774ad970c5c712b7"
    sha256 cellar: :any, arm64_sequoia:     "c44be28ec26d3cd6fda351d992cd537b3e044e96502b69a818f7904e13507a69"
    sha256 cellar: :any, arm64_linux:       "d91d75690ec18e463509564d4b62e1243006f42ed612f31aefbbcf9a0ad7d637"
    sha256 cellar: :any, x86_64_linux:      "e279713846e271e49cf242f956340d258f8624f8df31edb1d315955fe1ee5e1d"
  end

  head do
    url "https://github.com/clidey/whodb.git", branch: "main"

    resource "baml" do
      url "https://github.com/BoundaryML/baml.git", branch: "main"
    end
  end

  depends_on "go" => :build
  depends_on "protoc-gen-go" => :build
  depends_on "rust" => :build

  deny_network_access!

  def baml_version
    File.read("core/go.mod")[%r{github\.com/boundaryml/baml\s+v?(\d+(?:\.\d+)+)}i, 1]
  end

  def fetch
    resource("baml").stage("baml")
    system "git", "-C", "baml", "checkout", baml_version if build.head?
    system "go", "mod", "download"
    # Not using std_cargo_fetch_args as cbindgen needs all targets
    system "cargo", "fetch", "--locked", "--manifest-path", "baml/engine/language_client_cffi/Cargo.toml"
  end

  def install
    ENV["BAML_LIBRARY_DISABLE_DOWNLOAD"] = "true"
    ENV["BAML_LIBRARY_PATH"] = libexec/shared_library("libbaml_cffi")
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    ENV["PROTOC_GEN_GO_PATH"] = formula_opt_bin("protoc-gen-go")/"protoc-gen-go"

    system "cargo", "build", "--lib", "--release", "--manifest-path", "baml/engine/language_client_cffi/Cargo.toml",
           *std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
    libexec.install shared_library("baml/engine/target/release/libbaml_cffi")

    ldflags = %W[
      -X github.com/clidey/whodb/cli/pkg/version.Version=#{version}
      -X github.com/clidey/whodb/cli/pkg/version.Commit=#{tap.user}
      -X github.com/clidey/whodb/cli/pkg/version.BuildDate=#{time.iso8601}
      -X github.com/clidey/whodb/cli/internal/baml.BAMLVersion=#{baml_version}
    ]

    system "go", "build", *std_go_args(output: libexec/"whodb", ldflags:), "./cli"
    (bin/"whodb").write_env_script libexec/"whodb", BAML_LIBRARY_PATH: ENV["BAML_LIBRARY_PATH"]
    bin.install_symlink bin/"whodb" => "whodb-cli"

    generate_completions_from_executable(bin/"whodb", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/whodb version")

    output = shell_output("#{bin}/whodb connections list --format json")
    assert_kind_of Array, JSON.parse(output)
  end
end
