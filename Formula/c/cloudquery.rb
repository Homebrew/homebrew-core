class Cloudquery < Formula
  desc "Data movement tool to sync data from any source to any destination"
  homepage "https://www.cloudquery.io"
  url "https://github.com/cloudquery/cloudquery/archive/refs/tags/cli-v6.52.0.tar.gz"
  sha256 "118636a8d2b08da18fa65adce86635b91f72d05edd5a7ede26976a2ef40bbe59"
  license "MPL-2.0"
  head "https://github.com/cloudquery/cloudquery.git", branch: "main"

  livecheck do
    url :stable
    regex(/^cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "42fafb6f2696ae43824a5294cd0482b59fc3a370e6421a8c251d96a52600b233"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "286e89e458cbcbf9b29274d53cc1d99825b4cc12389d779fd6c24146073e701c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "286e89e458cbcbf9b29274d53cc1d99825b4cc12389d779fd6c24146073e701c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "286e89e458cbcbf9b29274d53cc1d99825b4cc12389d779fd6c24146073e701c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ae26eddd56d152402b5484ddfdc795cd994de1cb072868326de1ce02f7ecdfd2"
    sha256 cellar: :any,                 x86_64_linux:      "173f67ae48483444fdf2600d2781af6f7360331ca56fd94080090ec99e54adaf"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "cli"
  end

  def install
    cd "cli" do
      ldflags = "-X github.com/cloudquery/cloudquery/cli/v6/cmd.Version=#{version}"
      system "go", "build", *std_go_args(ldflags:)
    end
    generate_completions_from_executable(bin/"cloudquery", shell_parameter_format: :cobra)
  end

  test do
    system bin/"cloudquery", "init", "--source", "aws", "--destination", "bigquery"

    assert_path_exists testpath/"cloudquery.log"
    assert_match <<~YAML, (testpath/"aws_to_bigquery.yaml").read
      kind: source
      spec:
        # Source spec section
        name: aws
        path: cloudquery/aws
    YAML

    assert_match version.to_s, shell_output("#{bin}/cloudquery --version")
  end
end
