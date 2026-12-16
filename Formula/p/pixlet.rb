class Pixlet < Formula
  desc "App runtime and UX toolkit for pixel-based apps"
  homepage "https://github.com/tronbyt/pixlet"
  url "https://github.com/tronbyt/pixlet/archive/refs/tags/v0.56.0.tar.gz"
  sha256 "1867e867efe7442c52e9a05363a2cedfa537a23dd9411cf4644b48f1ef5bb7b7"
  license "Apache-2.0"
  head "https://github.com/tronbyt/pixlet.git", branch: "main"

  bottle do
    manifest_sha256 "fe45481cf0866ceb6a25f78d5706d3def13dfd884fcb466fa5b586b5bfe55ae6"
    sha256 cellar: :any, arm64_golden_gate: "f4aa7c82d469e6513496e8fb0c1ae0d2eca7ef92539e6ce74a25e4cae85f41a1"
    sha256 cellar: :any, arm64_tahoe:       "fc5c427a0ed6d08206553ed8f4ec121cc02b3f010c4e83349cee5cef15ba0fd7"
    sha256 cellar: :any, arm64_sequoia:     "1315c69baf07144f56d8e94e618a6e75fe06f06e4b4cee4d15673ade6bf436d7"
    sha256 cellar: :any, arm64_linux:       "2ad042eeff96466e42d8a45989ecf7d1dd96b526b26ede01ec0823d95f52f187"
    sha256 cellar: :any, x86_64_linux:      "36213ee9e20e5376b5d794af783bfd3e21bb33e0c1cc7321fd438e0583a09956"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "webp"

  deny_network_access!

  def fetch
    cd "frontend" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    cd "frontend" do
      system "npm", "run", "build"
    end

    ldflags = "-X github.com/tronbyt/pixlet/runtime.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:, tags: "gzip_fonts")

    generate_completions_from_executable(bin/"pixlet", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"hello.star").write <<~EOS
      load("render.star", "render")
      def main():
        return render.Root(child=render.Text("hello"))
    EOS
    system bin/"pixlet", "render", "hello.star", "-o", "out.webp"
    assert_path_exists testpath/"out.webp"
  end
end
