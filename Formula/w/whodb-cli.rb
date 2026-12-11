class WhodbCli < Formula
  desc "Database management CLI with TUI interface, MCP server support, AI, and more"
  homepage "https://whodb.com/"
  license "Apache-2.0"

  stable do
    url "https://github.com/clidey/whodb/archive/refs/tags/0.142.0.tar.gz"
    sha256 "5243a4fd7523a9a6ec03fa8fe293bb6029b6ff4cb05c3f992fe5ddebc0178f57"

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
    manifest_sha256 "009bb593c478b3cc9d12b3ed6afbaa0b8fdc61916f658de1131b7b51c9487d80"
    sha256 cellar: :any, arm64_golden_gate: "3c82c98737fa2fcc8f0ea596f037fe3f84693d1a102fe6478bfdc5222af66078"
    sha256 cellar: :any, arm64_tahoe:       "3975a3c8b22ea7bea4efb50dd8ff5bef3d4156823712aed7b7aa07f9099efdbf"
    sha256 cellar: :any, arm64_sequoia:     "e1fcd167cc4c1f8d83d6927ef3bab4526b51a3ca0957cb9eea7aaa0e34935e5b"
    sha256 cellar: :any, arm64_linux:       "53a3baa48f09e6a1327168c9c77556a0d934a54caaea969295919e9d58c799c1"
    sha256 cellar: :any, x86_64_linux:      "1203ac1b5e7c88b6859a93b313c32c48ee4dd4217879cd7b38cedd910ba2ee91"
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
