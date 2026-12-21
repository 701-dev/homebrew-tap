# Landin's formula in the tap 701-dev/tap:
#   brew install 701-dev/tap/landin
# scripts/bump-landin.py points it at a release.
class Landin < Formula
  desc "Compiler for the Landin systems programming language"
  homepage "https://www.701.dev/"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :tahoe

    on_arm do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.15/landin-0.2.15-aarch64-darwin.tar.gz"
      sha256 "35e0b95743507d967d8c8bd25fa0ce4339bcf3fd638c26cca6b82331528fbde1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.15/landin-0.2.15-aarch64-linux.tar.gz"
      sha256 "b31c8ac3ce4a41bd9c87d3d8d27d19a7b563648517d42b9c18bef44c8cdfe88b"
    end
    on_intel do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.15/landin-0.2.15-x86_64-linux.tar.gz"
      sha256 "61b80928465d80b226da40537cf60ad94afe20bd2227c09d54faf16f9d955457"
    end
  end

  def install
    # The archive is the install tree: refine finds lib/landin beside the
    # bin/ its executable is in, also when started through a symlink.
    prefix.install Dir["*"]
  end

  def caveats
    on_linux do
      <<~EOS
        refine links programs through the system's GCC driver. If none is
        installed, refine names the drivers it looked for.
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/refine version")
    # refine finds its split commands in libexec/landin through its own
    # resolved path, which Homebrew does not link into the prefix.
    assert_match "usage: refine svd", shell_output("#{bin}/refine svd --help")
    (testpath/"main.ldn").write <<~LANDIN
      import core/io
      import hosted/blocking

      public main: () -> (code: i32) =
          host := blocking.new()
          io.write(host, io.out(host), "Hello, world!\\n") else none
          code = 0
      end main
    LANDIN
    assert_equal "Hello, world!\n", shell_output("#{bin}/refine run main.ldn")
  end
end
