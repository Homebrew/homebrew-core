class Dockerfilegraph < Formula
  desc "Visualize your multi-stage Dockerfiles"
  homepage "https://github.com/patrickhoefler/dockerfilegraph"
  url "https://github.com/patrickhoefler/dockerfilegraph/archive/refs/tags/v0.21.1.tar.gz"
  sha256 "01734253f29eacdd6a94247452e6997b7aa47fe5559f6d31f01f739e06c0dd1c"
  license "MIT"
  head "https://github.com/patrickhoefler/dockerfilegraph.git", branch: "main"

  bottle do
    manifest_sha256 "e1414809e7c1bb1bf1b80f889521849a04bba8066e98b1c583588f38f511a015"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af88c5a7400d1b84e60361479b2e0e5ba4723ee49816571b9ccc4f1cfc830c08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af88c5a7400d1b84e60361479b2e0e5ba4723ee49816571b9ccc4f1cfc830c08"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af88c5a7400d1b84e60361479b2e0e5ba4723ee49816571b9ccc4f1cfc830c08"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f62633bff3430d4d807d0ccee171e2334d1c8fb109fc50e586ad040331c17ae"
    sha256 cellar: :any,                 x86_64_linux:      "b05149c411796a9e61b677d4cc0f5bc31f18dababa379f5c43aa99e780b7993e"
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
