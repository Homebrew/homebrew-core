class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "acfab2fccd105ad2770c8c04021f6b4d4c18d48e4e839bdb9d2b6b9c9952a37e"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "a1cef162ed303acac329854f0df7d9d2c92fc53a0fd5fd9c145334114e016f88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a512bf95dd2f47af7e7dac912e036c0ce6965f4cc7c636ecd97db515290c690"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "368b648e41961c76013cdd6d37d7ef1828fdc883255db228ed45ae11a93f5dff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "368b648e41961c76013cdd6d37d7ef1828fdc883255db228ed45ae11a93f5dff"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "368b648e41961c76013cdd6d37d7ef1828fdc883255db228ed45ae11a93f5dff"
    sha256 cellar: :any_skip_relocation, sonoma:            "dcc81fd87cccb77418e2cbbc70645b1e20f52c88ce72b9a9ef19e4f1bb5afbc8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ecace08c32bc5549e4497324406a26771783fbe0111aefb8fca6f75f2d04fff"
    sha256 cellar: :any,                 x86_64_linux:      "3475bfe96ec8bbda2ecee4396762c4a30f75701368010f41d0f1ffabb62f32d6"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"papeer", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/papeer version")

    output = shell_output("#{bin}/papeer list https://12factor.net/ --selector='section.concrete>article>h2>a'")
    assert_match "8  VIII. Concurrency", output
  end
end
