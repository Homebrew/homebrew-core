class Qsv < Formula
  desc "Ultra-fast CSV data-wrangling toolkit"
  homepage "https://qsv.dathere.com/"
  url "https://github.com/dathere/qsv/archive/refs/tags/30.0.0.tar.gz"
  sha256 "d859605b6a9e270de8e5f9875577a5d798a65a09aa9fd802b85c927861aac48d"
  license any_of: ["MIT", "Unlicense"]
  head "https://github.com/dathere/qsv.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "77ad658be5fa1183c36f681116135c71fa5019437a7f2408892991bd02cabec7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1cdd14e63513a8b302abc9445c08eae202a891097c5bc7a84d8a73b1e215d909"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "abdc0ad575298dea2748baae6d0d04733d0e732d33f1411c125eec3e5f5449e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca8b9d01aa3224f74b665eaa6898d8bf9521173e45cd68b5aece645421b398bf"
    sha256 cellar: :any,                 arm64_linux:       "4e6834c198da984c9376b7411ecb8aa0bdc4e15874c71b9965ca5205f5449c19"
    sha256 cellar: :any,                 x86_64_linux:      "af50d30093a495dfba5e8ea06b4f5bd9df47fb454c160a75b044a292acc613ab"
  end

  depends_on "cmake" => :build # for libz-ng-sys
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "libmagic"
    depends_on "openssl@4" # native-tls for the `viz_static` webdriver client
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Use explicit CPU target instead of "native" to avoid brittle behavior
    # see discussion at https://github.com/briansmith/ring/discussions/2528#discussioncomment-13196576
    ENV.append_to_rustflags "-C target-cpu=apple-m1" if OS.mac? && Hardware::CPU.arm?

    # Keep the large Polars-enabled build within CI time and memory limits.
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin"

    # Build `viz_static` without plotly's build-time webdriver download and default the
    # runtime driver to the `chromedriver` cask (`WEBDRIVER_PATH` overrides it)
    inreplace "Cargo.toml", '"plotly/static_export_default"', '"plotly/static_export_chromedriver"'
    ENV["WEBDRIVER_DOWNLOAD_PATH"] = HOMEBREW_PREFIX/"bin/chromedriver"

    features = %w[distrib_features lens]
    system "cargo", "install", "--profile", "release-luau", *std_cargo_args(features:)

    bash_completion.install "contrib/completions/examples/qsv.bash" => "qsv"
    fish_completion.install "contrib/completions/examples/qsv.fish"
    zsh_completion.install "contrib/completions/examples/qsv.zsh" => "_qsv"
    pwsh_completion.install "contrib/completions/examples/qsv.ps1" => "qsv"
  end

  def caveats
    <<~EOS
      `qsv viz` image export (PNG/SVG/PDF) needs Google Chrome and ChromeDriver:
        brew install --cask google-chrome chromedriver
      or set WEBDRIVER_PATH to an existing chromedriver binary.
    EOS
  end

  test do
    (testpath/"test.csv").write("first header,second header")
    assert_equal <<~CSV, shell_output("#{bin}/qsv stats test.csv")
      field,type,is_ascii,sum,min,max,range,sort_order,sortiness,min_length,max_length,sum_length,avg_length,stddev_length,variance_length,cv_length,mean,sem,geometric_mean,harmonic_mean,stddev,variance,cv,nullcount,n_negative,n_zero,n_positive,max_precision,sparsity
      first header,NULL,,,,,,,,,,,,,,,,,,,,,,0,,,,,
      second header,NULL,,,,,,,,,,,,,,,,,,,,,,0,,,,,
    CSV

    # Luau callbacks must report errors rather than aborting across the FFI boundary.
    (testpath/"overflow.csv").write("value\n1e308\n1e308\n")
    output = shell_output("#{bin}/qsv luau map total 'qsv_cumsum(value)' overflow.csv 2>&1", 1)
    assert_match "Luau errors encountered: 1", output
  end
end
