class Mruby < Formula
  desc "Lightweight implementation of the Ruby language"
  homepage "https://mruby.org/"
  url "https://github.com/mruby/mruby/archive/refs/tags/4.1.0.tar.gz"
  sha256 "4785adffb6d77ef14d3a4ae443e91304e751c1d4bb02d84ee5ff134635fac6e2"
  license "MIT"
  head "https://github.com/mruby/mruby.git", branch: "master"

  bottle do
    manifest_sha256 "df46c11dbfb1408cb343df0a4f73170b846534fbaa295e41fcb9c7df39ede862"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a94f50b7e226cafc980e61bb46bb324b4bfcb9ef3c86211487cd268ba77c8765"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f859e1abbb64a940a5d5a84655f51f9ee4c0ae26da057f70169a8d9d2ff2233f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59deb2f5ab101906de02a47e90416185abce928850b80254ec149e41c92b1720"
    sha256 cellar: :any,                 arm64_linux:       "e3960f9a9c39782b1674bbb9c2e45c9fde0ab9e6faecb7a2b99f6aa081bc7fdd"
    sha256 cellar: :any,                 x86_64_linux:      "be183c1608865f56c77b651affbc2735734f74ae14e39a910775fbd9cb2fa6e1"
  end

  depends_on "bison" => :build
  # Build scripts need Ruby 3 keyword argument semantics
  depends_on "ruby" => :build

  on_linux do
    depends_on "readline"
  end

  # Git submodule, not included in the release tarball
  resource "prism" do
    url "https://github.com/ruby/prism/archive/c0e37816e97e23e92524a4070e1b99a4025bc63f.tar.gz"
    version "c0e37816e97e23e92524a4070e1b99a4025bc63f"
    sha256 "1d90fcd65f78c361d8fb1f9a835611e3f48c1816471feed6764204f037f73383"

    livecheck do
      url "https://api.github.com/repos/mruby/mruby/contents/mrbgems/mruby-compiler/lib/prism?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def install
    (buildpath/"mrbgems/mruby-compiler/lib/prism").install resource("prism")

    cp "build_config/default.rb", buildpath/"homebrew.rb"
    inreplace buildpath/"homebrew.rb",
      "conf.gembox 'default'",
      "conf.gembox 'full-core'"
    ENV["MRUBY_CONFIG"] = buildpath/"homebrew.rb"

    system "make"

    cd "build/host/" do
      lib.install Dir["lib/*.a"]
      prefix.install %w[bin include mrbgems mrblib]
    end
  end

  test do
    system bin/"mruby", "-e", "true"
  end
end
