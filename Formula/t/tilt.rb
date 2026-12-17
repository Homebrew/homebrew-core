class Tilt < Formula
  desc "Define your dev environment as code. For microservice apps on Kubernetes"
  homepage "https://tilt.dev/"
  url "https://github.com/tilt-dev/tilt.git",
      tag:      "v0.38.0",
      revision: "56d5c6be58a630cee75c8ab96429b280e3b00aa4"
  license "Apache-2.0"
  head "https://github.com/tilt-dev/tilt.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "caf46d4afee2a6c0d814ac8650d6a1a36f78c9a56d42d661973c7572f406c21d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0002de66572d0b5883193314c30382adf9808db6ebcf15cfbc23363a41e42b8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74382fbf7396a8a08257dd144c9e380f9ee0a8b74604a26eaa8d0da7c7084409"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "068a703995bac27751f84961ffcbaeecd25544f0ee7310e00a5ef0bfe4b486f2"
    sha256 cellar: :any,                 arm64_linux:       "1c37f43c30cea57de3602d7cd7ba583c5706d85b7a7eacf7e7d708f18ea60675"
    sha256 cellar: :any,                 x86_64_linux:      "8eda1111fadbea9ecce552f43fc5deae988377527ab2c57b698726b74bd3a861"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "yarn" => :build

  deny_network_access!

  def fetch
    # Go dependencies are vendored, so only the frontend assets need
    # downloading; bundling them downloads yarn and npm packages.
    cd "web" do
      system "yarn", "install", "--immutable"
    end
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{Utils.git_head}
      -X main.date=#{time.iso8601}
    ]
    cd "web" do
      system "yarn", "build"
      (buildpath/"pkg/assets/build").install Pathname("build").children
    end
    system "go", "build", *std_go_args(ldflags:), "./cmd/tilt"

    generate_completions_from_executable(bin/"tilt", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tilt version")

    assert_match "Error: No tilt apiserver found: tilt-default", shell_output("#{bin}/tilt api-resources 2>&1", 1)
  end
end
