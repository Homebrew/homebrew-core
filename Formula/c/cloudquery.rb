class Cloudquery < Formula
  desc "Data movement tool to sync data from any source to any destination"
  homepage "https://www.cloudquery.io"
  url "https://github.com/cloudquery/cloudquery/archive/refs/tags/cli-v6.52.2.tar.gz"
  sha256 "ec33771321ab609d5150a111ab2b8935f20b283988d592ee8831563f6d50a468"
  license "MPL-2.0"
  head "https://github.com/cloudquery/cloudquery.git", branch: "main"

  livecheck do
    url :stable
    regex(/^cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "51e3324f62bee9ae27edc73e89bfd913b08f56deb2ba02b37ac4a8fe53a3453c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4761eb28a2d6bbedc85a71d8f7bcc74c3fbfb6c4a729eb8fc2347d18267408e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4761eb28a2d6bbedc85a71d8f7bcc74c3fbfb6c4a729eb8fc2347d18267408e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4761eb28a2d6bbedc85a71d8f7bcc74c3fbfb6c4a729eb8fc2347d18267408e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9a2b940c58bf9d9525e931d2572060a684c600d567754e9adacd9aceb5255bc1"
    sha256 cellar: :any,                 x86_64_linux:      "26583291c17c2c1ee5c32715b3aa34f21af8019a7ebbcef04576e1d8a1489395"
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
