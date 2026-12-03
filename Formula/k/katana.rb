class Katana < Formula
  desc "Crawling and spidering framework"
  homepage "https://github.com/projectdiscovery/katana"
  url "https://github.com/projectdiscovery/katana/archive/refs/tags/v1.9.0.tar.gz"
  sha256 "d5b3d4f6facb1f6c0e888f031d46ac0d383d42906e1bcdbeb3305fca1695a405"
  license "MIT"
  head "https://github.com/projectdiscovery/katana.git", branch: "dev"

  bottle do
    manifest_sha256 "d75f519582687691a1ca2cdafafad1a176adea054e763d57d7a57596f9b4745c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "070657f463989108a01e4f29c34af353a109ca6920a732eb44b6525d048be119"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "070657f463989108a01e4f29c34af353a109ca6920a732eb44b6525d048be119"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "070657f463989108a01e4f29c34af353a109ca6920a732eb44b6525d048be119"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "95e821f806a55f478e9b01521235be08ef9d1cde799fd52d16eaa511ab55ccfb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "afdb9f0b997bf83b1135c8f449d6639549d4e413cd3d29e2541fe8f1c3643f0c"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    # Replace self-update with a notice; brew manages updates.
    inreplace "internal/runner/banner.go" do |s|
      s.gsub! 'updateutils "github.com/projectdiscovery/utils/update"',
              '_ "github.com/projectdiscovery/utils/update"'
      s.gsub! 'updateutils.GetUpdateToolCallback("katana", version)()',
              'gologger.Info().Msgf("Run `brew upgrade katana` to update.")'
    end

    ldflags = %W[-X github.com/projectdiscovery/katana/internal/runner.version=v#{version}]
    system "go", "build", *std_go_args(ldflags: ldflags), "./cmd/katana"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/katana -version 2>&1")
    assert_match "Started standard crawling", shell_output("#{bin}/katana -u 127.0.0.1 2>&1")
  end
end
