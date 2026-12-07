CXX = clang++
CXXFLAGS = -I../common -Iobjs -O2 -Wall -std=c++11
ISPC = ispc
ISPCFLAGS = -O3 --target=neon-i32x8 --arch=aarch64 --pic

APP_NAME = saxpy
OBJDIR = objs
COMMONDIR = ../common

TASKSYS_LIB = -pthread

OBJS = $(OBJDIR)/main.o \
       $(OBJDIR)/saxpySerial.o \
       $(OBJDIR)/saxpy_ispc.o \
       $(OBJDIR)/tasksys.o

.PHONY: all clean dirs

all: $(APP_NAME)

dirs:
	mkdir -p $(OBJDIR)

$(APP_NAME): dirs $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $(OBJS) $(TASKSYS_LIB)

$(OBJDIR)/main.o: main.cpp $(OBJDIR)/saxpy_ispc.h
	$(CXX) $(CXXFLAGS) -c main.cpp -o $@

$(OBJDIR)/saxpySerial.o: saxpySerial.cpp | dirs
	$(CXX) $(CXXFLAGS) -c saxpySerial.cpp -o $@

$(OBJDIR)/tasksys.o: $(COMMONDIR)/tasksys.cpp | dirs
	$(CXX) $(CXXFLAGS) -c $(COMMONDIR)/tasksys.cpp -o $@

$(OBJDIR)/saxpy_ispc.stamp: saxpy.ispc | dirs
	$(ISPC) $(ISPCFLAGS) saxpy.ispc \
		-o $(OBJDIR)/saxpy_ispc.o \
		-h $(OBJDIR)/saxpy_ispc.h
	touch $@

$(OBJDIR)/saxpy_ispc.o $(OBJDIR)/saxpy_ispc.h: $(OBJDIR)/saxpy_ispc.stamp

clean:
	rm -rf $(OBJDIR) $(APP_NAME)
