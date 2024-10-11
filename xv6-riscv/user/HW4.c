#include "kernel/types.h"
#include "user/user.h"

int main(int argc, char *argv[]){
    int magic; // variable to store the magic number

    magic = getmag();
    printf("current magic number is the following: %d\n",magic);

    incmag(3);  // increment the magic number by 3

    magic = getmag();
    printf("current magic number is the following: %d\n",magic);

    // now check the system calls for process name
    printf("current process name:");

    gpname();  // getProcName should print the name to the screen

    printf("\n");  // still need a new line

    mpname("newName");  // now change the proc name to newName

    printf("The process name is now: ");
    gpname();
    printf("\n");

    magic = getmag();
    printf("current magic number is the following: %d\n",magic);

    // Now change the magic number back to what is was by incrementing
    // by -3
    incmag(-3);

    magic = getmag();
    printf("current magic number is the following: %d\n",magic);

    return 0;
}
