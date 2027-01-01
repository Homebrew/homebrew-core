class Dockerfilegraph < Formula
  desc "Visualize your multi-stage Dockerfiles"
  homepage "https://github.com/patrickhoefler/dockerfilegraph"
  url "https://github.com/patrickhoefler/dockerfilegraph/archive/refs/tags/v0.21.2.tar.gz"
  sha256 "f68cc994d094f398fbb6a3deceba46eb00563974ff5fff48ef3cc3d7d086eb9c"
  license "MIT"
  head "https://github.com/patrickhoefler/dockerfilegraph.git", branch: "main"

  bottle do
    manifest_sha256 "1416bd0726b301903fcddf43ddb99ed3451475478e49d88bc1941c7028ea1227"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f973e32f3046d1412f1d404b17a11522852117f6254a1613985c9503e3f44abf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f973e32f3046d1412f1d404b17a11522852117f6254a1613985c9503e3f44abf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f973e32f3046d1412f1d404b17a11522852117f6254a1613985c9503e3f44abf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b9094f9410756074dd4d4625e2f711d1059805ffc229f188b1fbe0ca01caf43a"
    sha256 cellar: :any,                 x86_64_linux:      "d35d5dc695ae5f85cc089d7254edbedb5ba39b03811a13730b16ee5d795a0548"
  end

  depends_on "go" => :build
  depends_on "graphviz"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/patrickhoefler/dockerfilegraph/internal/cmd.gitVersion=#{version}
      -X github.com/patrickhoefler/dockerfilegraph/internal/cmd.gitCommit=#{tap.user}
      -X github.com/patrickhoefler/dockerfilegraph/internal/cmd.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"dockerfilegraph", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dockerfilegraph --version")

    (testpath/"Dockerfile").write <<~DOCKERFILE
      FROM alpine AS base
      RUN echo "Hello, World!" > /hello.txt

      FROM base AS final
      COPY --from=base /hello.txt /hello.txt
    DOCKERFILE

    output = shell_output("#{bin}/dockerfilegraph --filename Dockerfile")
    assert_match "Successfully created Dockerfile.pdf", output
    assert_path_exists testpath/"Dockerfile.pdf"
  end
end
