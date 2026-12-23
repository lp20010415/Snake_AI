import subprocess
from pathlib import Path

class SnakeEnv:
    obvervation_size = 6 * 40 * 50

    def __init__(self, executable):
        executable = Path(executable).resolve()

        self.process =  subprocess.Popen(
            [str(executable), "--env"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            cwd=str(executable.parent),
        )

    def _request(self, command):
        self.process.stdin.write(command + "\n")
        self.process.stdin.flush()

        line = self.process.stdout.readline()
        if not line:
            raise RuntimeError("C++ environment exited unexpectedly")

        if line.startswith("ERROR"):
            raise RuntimeError(line.strip())

        values = line.split()

        if len(values) != self.obvervation_size + 2:
            raise RuntimeError(f"Unexpected response: {len(values)} fields")

        reward = float(values[0])
        terminated = values[1] == "1"
        observation = [float(value) for value in values[2:]]

        return observation, reward, terminated

    def reset(self, seed=None):
        if seed is None:
            command = "reset"
        else:
            command = f"reset_random {seed}"
            
        observation, _, _ = self._request(command)
        return observation

    def step(self, action):
        if action not in (0, 1, 2):
            raise ValueError("Action must be 0, 1 or 2")
        return self._request(f"step {action}")

    def close(self):
        if self.process.poll() is None:
            try:
                self.process.stdin.write("quit\n")
                self.process.stdin.flush()
            except (BrokenPipeError, OSError):
                pass
            finally:
                try:
                    self.process.stdin.close()
                except OSError:
                    pass

            try:
                self.process.wait(timeout=3)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait()

        self.process.stdout.close()
        