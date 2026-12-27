class Mruby < Formula
  desc "Lightweight implementation of the Ruby language"
  homepage "https://mruby.org/"
  url "https://github.com/mruby/mruby/archive/refs/tags/4.1.1.tar.gz"
  sha256 "05e20d99966fc91852accbd1fd285152ca33cc64d5f3274e608cff96c329c377"
  license "MIT"
  head "https://github.com/mruby/mruby.git", branch: "master"

  bottle do
    manifest_sha256 "1b2f63ddb37193f28aa51a97c2ca075153aad19b248636684164f6c48ce0ce66"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc6b302861bdea8f2ec73b85ed7e83e2a3ec05baaa48cb963dbe14946a161dee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97f199d5f777518b62c9b842e897fc657ac4edb6befc9f1f18066e8878db81e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "adaa68b214b918984b3ea2edcc6ead925b14955437a8408863f8d8aebc87877c"
    sha256 cellar: :any,                 arm64_linux:       "cff3108fb6201000d19042e83418cf66b2c92a160ca7a5d08068364547eb41f2"
    sha256 cellar: :any,                 x86_64_linux:      "0adf081df93f82b26d9d669c327c38cc03d97bfa9860083598c92338df8c3c54"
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
