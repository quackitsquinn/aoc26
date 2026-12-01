import std::io;
import std::core::string;
import std::collections;
import std::sort;

struct Crate
{
	int id;
	int refcount;
}


fn sz? Crate.to_format(Crate* self, Formatter* formatter) @dynamic
{
	return formatter.printf("Crate {id: %s, rc: %s}", self.id, self.refcount);
}

fn void? day1()
{
	io::printn("aoc day 1!");
	char[] input_raw = io::file::load(mem, "resources/day1.txt")!;
	io::printfn("read %d bytes", input_raw.len);
	defer free(input_raw);

	String input       = (String)input_raw;
	Splitter splitter  = input.tokenize("\n");
	String? maybe_line = splitter.next();
	HashMap{int, int} seen;
	defer seen.free();
	while (try line = maybe_line)
	{
		defer maybe_line = splitter.next();
		io::printfn("line: %s", line);
		int value = line.to_int()!!;
		if (seen.has_key(value))
		{
			seen[value] += 1;
		}
		else
		{
			seen[value] = 1;
		}
	}

	@pool()
	{
		Crate[] entries = std::core::mem::talloc_array(Crate, seen.len());

		int i = 0;
		foreach (entry : seen.iter())
		{
			defer i += 1;
			entries[i] = { entry.key, entry.value };
		}

		sort::quicksort(entries, fn int (Crate v0, Crate v1) => (v1.refcount - v0.refcount));

		io::printn(entries[0..2]);

		int v = 1;
		foreach (Crate entry : entries[0..2])
		{
			v *= entry.id;
		}
		io::printfn("result step 1: %s", v);
	};


	@pool()
	{
		Crate[] entries = std::core::mem::talloc_array(Crate, seen.len());

		int i = 0;
		foreach (entry : seen.iter())
		{
			defer i += 1;
			entries[i] = { entry.key, entry.value };
		}

		sort::quicksort(entries, fn int (Crate v0, Crate v1) => (v0.refcount - v1.refcount));

		io::printn(entries[0..2]);

		int v = 1;
		foreach (Crate entry : entries[0..2])
		{
			v *= entry.id;
		}
		io::printfn("result step 2: %s", v);
	};
}
