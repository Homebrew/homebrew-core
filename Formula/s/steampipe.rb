class Steampipe < Formula
  desc "Use SQL to instantly query your cloud services"
  homepage "https://steampipe.io/"
  url "https://github.com/turbot/steampipe/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "d13c2d33c89a8f87a690679c2c00b865cd6ccd51287f52b3ee08a34fd9deefd9"
  license "AGPL-3.0-only"
  head "https://github.com/turbot/steampipe.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6e9620a211c0b958d7c18d42743b55a09b3a1d98e80714e099fe9ba8d37cbcbf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "730c8c234dd383aff1e80a9418ef75e7be060bc00b55b56266342e5a6d6c6057"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a3c0039f5f6f0bfee2fefeb04bcde5329d626533ef4194baef1a18399b2d556"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0dd7fd326a549ddf4bd992e6502c40d1162e5113eb159bb88e14e8684f4c0d6d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "501e3e85db48859f1644646974c48de466d08aa52aeb995e15681b4ac065d1e0"
    sha256 cellar: :any,                 x86_64_linux:      "02285969c6b24967e7dc10b71fdf180a768adf3f67ceec44c406a837a05cda99"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:, tags: "http2legacy")

    generate_completions_from_executable(bin/"steampipe", shell_parameter_format: :cobra)
  end

  test do
    ENV["STEAMPIPE_INSTALL_DIR"] = testpath

    output = shell_output("#{bin}/steampipe service status")
    assert_match "Steampipe service is not installed", output

    assert_match version.to_s, shell_output("#{bin}/steampipe --version")
  end
end
