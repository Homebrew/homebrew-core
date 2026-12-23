class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.3.1/LocalAI-v5.3.1-source.tar.gz"
  sha256 "b2266858835d4ba3d58dd6bdd12dc958a1aa1a421ef9551406fc52fe972fae19"
  license "MIT"
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "5111417725b42da478d1f72838d207ba2a306f61bc0c0dbcef78f18a38a03a8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2c11d99714a859496a92a8baf02efdab8b4568b8c1023c56f5eae6dc56dbd3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04f77730cca1b9a430f8f02ffc732d4621a13870c826147f2588e16e7ced4fcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4371125dd36e6934af2eca22ffbc2831c63f5c1cf59fe47208ac37ab0f547945"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f133bb2f0225e53eaff9078e05582878cb92a859abbef9e286ab56fe7a9f8e0"
    sha256 cellar: :any,                 x86_64_linux:      "95fedf3ae9cf9483db501e59440abfb54bf368d8f16b33b01daf525b2ef40c91"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "protobuf" => :build
  depends_on "protoc-gen-go" => :build
  depends_on "protoc-gen-go-grpc" => :build

  allow_network_access! :test

  def fetch
    # Use local path as need to inject brew formulae paths later on
    ENV["GOPATH"] = buildpath/"go"

    system "go", "mod", "download"
    cd "core/http/react-ui" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
  end

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?
    ENV["GOPATH"] = buildpath/"go"

    # Avoid `make install-go-tools` building protoc-gen-go*
    touch "install-go-tools"
    (buildpath/"go/bin").install_symlink formula_opt_bin("protoc-gen-go")/"protoc-gen-go"
    (buildpath/"go/bin").install_symlink formula_opt_bin("protoc-gen-go-grpc")/"protoc-gen-go-grpc"

    # Avoid `make protoc` downloading prebuilt protoc
    buildpath.install_symlink formula_opt_bin("protobuf")/"protoc"

    # Upstream only treats a `v`-prefixed version as a tagged release
    args = ["VERSION=v#{version}"] if build.stable?
    system "make", "build", *args
    bin.install "local-ai"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/local-ai --version")

    addr = "127.0.0.1:#{free_port}"

    # The add-on owner opens `/` at startup, which the Linux test sandbox denies
    with_test_process(bin/"local-ai", "run", "--address", addr, "--addons-enabled=false") do
      sleep 5

      response = shell_output("curl -s -i #{addr}/readyz")
      assert_match "HTTP/1.1 200 OK", response
    end
  end
end
